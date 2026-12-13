import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/storage_keys.dart';
import '../../core/utils/result.dart';
import '../../services/firebase/firebase_config.dart';
import '../local/database_helper.dart';
import '../local/tables.dart';
import '../models/user_profile.dart';
import '../models/user_settings.dart';

/// Handles authentication and user profile persistence across Firebase and
/// offline local SQLite storage.
class AuthRepository {
  AuthRepository({
    required DatabaseHelper dbHelper,
    required SharedPreferences prefs,
  })  : _dbHelper = dbHelper,
        _prefs = prefs;

  final DatabaseHelper _dbHelper;
  final SharedPreferences _prefs;
  final Uuid _uuid = const Uuid();

  static const String _demoUserId = 'demo-user-digicalc';

  String _hashPassword(String password, String salt) {
    final bytes = utf8.encode('$salt::$password');
    return sha256.convert(bytes).toString();
  }

  Future<Result<UserProfile?>> restoreSession() async {
    try {
      if (FirebaseConfig.isFirebaseAvailable) {
        final fbUser = fb.FirebaseAuth.instance.currentUser;
        if (fbUser != null) {
          final profile = await _upsertLocalUserFromFirebase(fbUser);
          await _prefs.setString(StorageKeys.activeUserId, profile.id);
          return Success(profile);
        }
      }

      final activeId = _prefs.getString(StorageKeys.activeUserId);
      if (activeId == null || activeId.isEmpty) {
        return const Success(null);
      }

      final db = await _dbHelper.database;
      final rows = await db.query(
        DbTables.users,
        where: 'id = ?',
        whereArgs: [activeId],
        limit: 1,
      );
      if (rows.isEmpty) {
        await _prefs.remove(StorageKeys.activeUserId);
        return const Success(null);
      }
      return Success(UserProfile.fromMap(rows.first));
    } catch (e) {
      return Failure('Could not restore session.', error: e);
    }
  }

  Future<Result<UserProfile>> registerWithEmail({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final cleanName = fullName.trim();

    try {
      if (FirebaseConfig.isFirebaseAvailable) {
        final cred =
            await fb.FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: normalizedEmail,
          password: password,
        );
        await cred.user?.updateDisplayName(cleanName);
        await cred.user?.sendEmailVerification();
        final fbUser = fb.FirebaseAuth.instance.currentUser!;
        final profile = await _upsertLocalUserFromFirebase(
          fbUser,
          fallbackName: cleanName,
        );
        await _prefs.setString(StorageKeys.activeUserId, profile.id);
        await _prefs.setBool(StorageKeys.isDemoMode, false);
        return Success(profile);
      }

      final db = await _dbHelper.database;
      final existing = await db.query(
        DbTables.users,
        where: 'email = ?',
        whereArgs: [normalizedEmail],
        limit: 1,
      );
      if (existing.isNotEmpty) {
        return const Failure('An account with this email already exists.');
      }

      final now = DateTime.now();
      final userId = _uuid.v4();
      final salt = _uuid.v4();
      final passwordHash = _hashPassword(password, salt);

      final profile = UserProfile(
        id: userId,
        email: normalizedEmail,
        fullName: cleanName,
        emailVerified: false,
        isDemoAccount: false,
        createdAt: now,
        updatedAt: now,
      );

      await db.insert(DbTables.users, {
        ...profile.toMap(),
        'password_hash': passwordHash,
        'password_salt': salt,
      });

      await _ensureDefaultSettings(db, userId, now);
      await _prefs.setString(StorageKeys.activeUserId, userId);
      await _prefs.setBool(StorageKeys.isDemoMode, false);

      return Success(profile);
    } on fb.FirebaseAuthException catch (e) {
      return Failure(e.message ?? 'Registration failed.', error: e);
    } catch (e) {
      return Failure('Unable to create account.', error: e);
    }
  }

  Future<Result<UserProfile>> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();

    try {
      if (FirebaseConfig.isFirebaseAvailable) {
        final cred = await fb.FirebaseAuth.instance.signInWithEmailAndPassword(
          email: normalizedEmail,
          password: password,
        );
        final profile = await _upsertLocalUserFromFirebase(cred.user!);
        await _prefs.setString(StorageKeys.activeUserId, profile.id);
        await _prefs.setBool(StorageKeys.isDemoMode, false);
        return Success(profile);
      }

      final db = await _dbHelper.database;
      final rows = await db.query(
        DbTables.users,
        where: 'email = ?',
        whereArgs: [normalizedEmail],
        limit: 1,
      );
      if (rows.isEmpty) {
        return const Failure('No account found for that email address.');
      }

      final row = rows.first;
      final salt = row['password_salt'] as String?;
      final storedHash = row['password_hash'] as String?;
      if (salt == null ||
          storedHash == null ||
          _hashPassword(password, salt) != storedHash) {
        return const Failure('Incorrect email or password.');
      }

      final profile = UserProfile.fromMap(row);
      await _prefs.setString(StorageKeys.activeUserId, profile.id);
      await _prefs.setBool(StorageKeys.isDemoMode, profile.isDemoAccount);
      return Success(profile);
    } on fb.FirebaseAuthException catch (e) {
      return Failure(e.message ?? 'Sign in failed.', error: e);
    } catch (e) {
      return Failure('Unable to sign in right now.', error: e);
    }
  }

  Future<Result<UserProfile>> signInDemoUser() async {
    try {
      final db = await _dbHelper.database;
      final now = DateTime.now();
      final existing = await db.query(
        DbTables.users,
        where: 'id = ?',
        whereArgs: [_demoUserId],
        limit: 1,
      );

      final UserProfile profile;
      if (existing.isEmpty) {
        profile = UserProfile(
          id: _demoUserId,
          email: 'demo@digicalc.local',
          fullName: 'DigiCalc Explorer',
          emailVerified: true,
          isDemoAccount: true,
          createdAt: now,
          updatedAt: now,
        );
        await db.insert(DbTables.users, profile.toMap());
        await _ensureDefaultSettings(db, _demoUserId, now);
      } else {
        profile = UserProfile.fromMap(existing.first);
      }

      await _prefs.setString(StorageKeys.activeUserId, profile.id);
      await _prefs.setBool(StorageKeys.isDemoMode, true);
      return Success(profile);
    } catch (e) {
      return Failure('Could not start Demo Mode.', error: e);
    }
  }

  Future<Result<void>> sendPasswordReset(String email) async {
    final normalizedEmail = email.trim().toLowerCase();
    try {
      if (FirebaseConfig.isFirebaseAvailable) {
        await fb.FirebaseAuth.instance
            .sendPasswordResetEmail(email: normalizedEmail);
        return const Success(null);
      }
      // Local mode: verify email exists so the user gets honest feedback.
      final db = await _dbHelper.database;
      final rows = await db.query(
        DbTables.users,
        where: 'email = ?',
        whereArgs: [normalizedEmail],
        limit: 1,
      );
      if (rows.isEmpty) {
        return const Failure('No local account matches that email address.');
      }
      return const Success(null);
    } on fb.FirebaseAuthException catch (e) {
      return Failure(e.message ?? 'Could not send reset email.', error: e);
    } catch (e) {
      return Failure('Password reset failed.', error: e);
    }
  }

  Future<Result<void>> sendEmailVerification() async {
    try {
      if (FirebaseConfig.isFirebaseAvailable) {
        final user = fb.FirebaseAuth.instance.currentUser;
        if (user == null) {
          return const Failure('No signed-in user.');
        }
        await user.sendEmailVerification();
        return const Success(null);
      }
      return const Failure(
        'Email verification requires Firebase configuration. You are in Local Mode.',
      );
    } catch (e) {
      return Failure('Could not send verification email.', error: e);
    }
  }

  Future<Result<void>> signOut() async {
    try {
      if (FirebaseConfig.isFirebaseAvailable) {
        await fb.FirebaseAuth.instance.signOut();
      }
      await _prefs.remove(StorageKeys.activeUserId);
      await _prefs.remove(StorageKeys.isDemoMode);
      return const Success(null);
    } catch (e) {
      return Failure('Could not sign out.', error: e);
    }
  }

  Future<Result<void>> deleteAccount(String userId) async {
    try {
      if (FirebaseConfig.isFirebaseAvailable) {
        await fb.FirebaseAuth.instance.currentUser?.delete();
      }
      final db = await _dbHelper.database;
      await db.delete(
        DbTables.users,
        where: 'id = ?',
        whereArgs: [userId],
      );
      await _prefs.remove(StorageKeys.activeUserId);
      await _prefs.remove(StorageKeys.isDemoMode);
      return const Success(null);
    } on fb.FirebaseAuthException catch (e) {
      return Failure(
        e.message ?? 'Re-authentication may be required to delete your account.',
        error: e,
      );
    } catch (e) {
      return Failure('Could not delete account.', error: e);
    }
  }

  Future<UserProfile> _upsertLocalUserFromFirebase(
    fb.User fbUser, {
    String? fallbackName,
  }) async {
    final db = await _dbHelper.database;
    final now = DateTime.now();
    final profile = UserProfile(
      id: fbUser.uid,
      email: fbUser.email ?? '',
      fullName: (fbUser.displayName?.trim().isNotEmpty ?? false)
          ? fbUser.displayName!.trim()
          : (fallbackName ?? 'DigiCalc User'),
      photoUrl: fbUser.photoURL,
      emailVerified: fbUser.emailVerified,
      isDemoAccount: false,
      createdAt: fbUser.metadata.creationTime ?? now,
      updatedAt: now,
    );

    await db.insert(
      DbTables.users,
      profile.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await _ensureDefaultSettings(db, profile.id, now);
    return profile;
  }

  Future<void> _ensureDefaultSettings(
    Database db,
    String userId,
    DateTime now,
  ) async {
    final existing = await db.query(
      DbTables.userSettings,
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (existing.isEmpty) {
      await db.insert(
        DbTables.userSettings,
        UserSettings(userId: userId, updatedAt: now).toMap(),
      );
    }
  }
}

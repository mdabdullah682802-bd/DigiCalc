import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/utils/result.dart';
import '../../data/local/database_helper.dart';
import '../../data/local/tables.dart';
import '../firebase/firebase_config.dart';

/// Synchronizes offline SQLite records to Cloud Firestore under `/users/{uid}/...`
/// when Firebase is configured and a non-demo user is signed in.
class CloudSyncService {
  CloudSyncService(this._dbHelper);

  final DatabaseHelper _dbHelper;

  Future<Result<DateTime>> syncUserData({
    required String userId,
    required bool isDemoAccount,
  }) async {
    if (!FirebaseConfig.isFirebaseAvailable) {
      return const Failure(
        'Firebase is not configured. Data remains safely stored in local SQLite.',
      );
    }
    if (isDemoAccount) {
      return const Failure(
        'Demo accounts are local-only and are not synced to Firebase.',
      );
    }

    try {
      final firestore = FirebaseFirestore.instance;
      final db = await _dbHelper.database;
      final batch = firestore.batch();
      final userRef = firestore.collection('users').doc(userId);

      final tasks = await db.query(
        DbTables.tasks,
        where: 'user_id = ?',
        whereArgs: [userId],
      );
      for (final row in tasks) {
        final docId = row['id']! as String;
        batch.set(
          userRef.collection('tasks').doc(docId),
          row,
          SetOptions(merge: true),
        );
      }

      final habits = await db.query(
        DbTables.habits,
        where: 'user_id = ?',
        whereArgs: [userId],
      );
      for (final row in habits) {
        final docId = row['id']! as String;
        batch.set(
          userRef.collection('habits').doc(docId),
          row,
          SetOptions(merge: true),
        );
      }

      final notes = await db.query(
        DbTables.studyNotes,
        where: 'user_id = ?',
        whereArgs: [userId],
      );
      for (final row in notes) {
        final docId = row['id']! as String;
        batch.set(
          userRef.collection('study_notes').doc(docId),
          row,
          SetOptions(merge: true),
        );
      }

      await batch.commit();
      return Success(DateTime.now());
    } catch (e) {
      return Failure('Cloud sync failed: $e', error: e);
    }
  }
}

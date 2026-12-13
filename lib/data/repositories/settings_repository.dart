import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../../core/constants/storage_keys.dart';
import '../local/database_helper.dart';
import '../local/tables.dart';
import '../models/user_settings.dart';

/// Persists theme, onboarding, and user preferences locally.
class SettingsRepository {
  SettingsRepository({
    required DatabaseHelper dbHelper,
    required SharedPreferences prefs,
  })  : _dbHelper = dbHelper,
        _prefs = prefs;

  final DatabaseHelper _dbHelper;
  final SharedPreferences _prefs;

  bool isOnboardingCompleted() {
    return _prefs.getBool(StorageKeys.onboardingCompleted) ?? false;
  }

  Future<void> setOnboardingCompleted(bool completed) async {
    await _prefs.setBool(StorageKeys.onboardingCompleted, completed);
  }

  ThemeMode getThemeMode() {
    final raw = _prefs.getString(StorageKeys.themeMode) ?? 'system';
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == raw,
      orElse: () => ThemeMode.system,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setString(StorageKeys.themeMode, mode.name);
  }

  Future<UserSettings> loadUserSettings(String userId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.userSettings,
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isNotEmpty) {
      return UserSettings.fromMap(rows.first);
    }
    final defaults = UserSettings(userId: userId, updatedAt: DateTime.now());
    await db.insert(
      DbTables.userSettings,
      defaults.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return defaults;
  }

  Future<void> saveUserSettings(UserSettings settings) async {
    final db = await _dbHelper.database;
    await db.insert(
      DbTables.userSettings,
      settings.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await setThemeMode(settings.themeMode);
  }
}

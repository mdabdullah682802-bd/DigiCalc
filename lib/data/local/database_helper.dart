import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'tables.dart';

/// Manages the local SQLite database for offline-first DigiCalc persistence.
class DatabaseHelper {
  DatabaseHelper({this.dbPathOverride});

  static const String _databaseName = 'digicalc.db';
  static const int _databaseVersion = 2;

  final String? dbPathOverride;
  Database? _database;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null && existing.isOpen) {
      return existing;
    }
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path =
        dbPathOverride ?? p.join(await getDatabasesPath(), _databaseName);

    return openDatabase(
      path,
      version: _databaseVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ${DbTables.users} (
        id TEXT PRIMARY KEY,
        email TEXT NOT NULL UNIQUE,
        full_name TEXT NOT NULL,
        password_hash TEXT,
        password_salt TEXT,
        photo_url TEXT,
        email_verified INTEGER NOT NULL DEFAULT 0,
        is_demo_account INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DbTables.userSettings} (
        user_id TEXT PRIMARY KEY,
        daily_screen_time_goal_minutes INTEGER NOT NULL DEFAULT 180,
        daily_study_goal_minutes INTEGER NOT NULL DEFAULT 120,
        daily_focus_goal_minutes INTEGER NOT NULL DEFAULT 90,
        theme_mode TEXT NOT NULL DEFAULT 'system',
        language_code TEXT NOT NULL DEFAULT 'en',
        compact_layout INTEGER NOT NULL DEFAULT 0,
        reduce_animations INTEGER NOT NULL DEFAULT 0,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES ${DbTables.users}(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DbTables.dailyCheckins} (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        date_key TEXT NOT NULL,
        mood TEXT NOT NULL,
        reflection TEXT,
        created_at TEXT NOT NULL,
        UNIQUE(user_id, date_key),
        FOREIGN KEY (user_id) REFERENCES ${DbTables.users}(id) ON DELETE CASCADE
      )
    ''');

    await _createPhase3Tables(db);
  }

  Future<void> _createPhase3Tables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${DbTables.tasks} (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        priority TEXT NOT NULL,
        due_date TEXT,
        is_completed INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${DbTables.habits} (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        name TEXT NOT NULL,
        frequency TEXT NOT NULL DEFAULT 'daily',
        streak INTEGER NOT NULL DEFAULT 0,
        completed_today INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${DbTables.habitCompletions} (
        id TEXT PRIMARY KEY,
        habit_id TEXT NOT NULL,
        date_key TEXT NOT NULL,
        UNIQUE(habit_id, date_key),
        FOREIGN KEY (habit_id) REFERENCES ${DbTables.habits}(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${DbTables.focusSessions} (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        mode TEXT NOT NULL,
        duration_minutes INTEGER NOT NULL,
        distractions INTEGER NOT NULL DEFAULT 0,
        notes TEXT,
        completed_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${DbTables.studySubjects} (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        name TEXT NOT NULL,
        color_hex INTEGER NOT NULL,
        chapters_done INTEGER NOT NULL DEFAULT 0,
        total_chapters INTEGER NOT NULL DEFAULT 8,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${DbTables.studySessions} (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        subject_name TEXT NOT NULL,
        duration_minutes INTEGER NOT NULL,
        notes TEXT,
        completed_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${DbTables.studyNotes} (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        title TEXT NOT NULL,
        subject TEXT NOT NULL,
        body TEXT NOT NULL,
        bookmarked INTEGER NOT NULL DEFAULT 0,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${DbTables.examsAssignments} (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        title TEXT NOT NULL,
        kind TEXT NOT NULL,
        due_date TEXT NOT NULL,
        completed INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${DbTables.detoxChallenges} (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        duration_hours INTEGER NOT NULL,
        completed INTEGER NOT NULL DEFAULT 0,
        started_at TEXT NOT NULL,
        ended_at TEXT
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createPhase3Tables(db);
    }
  }

  Future<void> close() async {
    final db = _database;
    if (db != null && db.isOpen) {
      await db.close();
      _database = null;
    }
  }
}

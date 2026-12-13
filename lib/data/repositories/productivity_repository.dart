import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/date_time_utils.dart';
import '../local/database_helper.dart';
import '../local/tables.dart';
import '../models/focus_session.dart';
import '../models/habit_item.dart';
import '../models/task_item.dart';

/// Offline-first SQLite repository for Tasks, Habits, and Focus Sessions.
class ProductivityRepository {
  ProductivityRepository(this._dbHelper);

  final DatabaseHelper _dbHelper;
  final Uuid _uuid = const Uuid();

  // --- Tasks ---

  Future<List<TaskItem>> getTasks(String userId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.tasks,
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'is_completed ASC, created_at DESC',
    );
    return rows.map(TaskItem.fromMap).toList();
  }

  Future<TaskItem> createTask({
    required String userId,
    required String title,
    required String category,
    required String priority,
    DateTime? dueDate,
  }) async {
    final now = DateTime.now();
    final task = TaskItem(
      id: _uuid.v4(),
      userId: userId,
      title: title.trim(),
      category: category,
      priority: priority,
      dueDate: dueDate,
      isCompleted: false,
      createdAt: now,
      updatedAt: now,
    );
    final db = await _dbHelper.database;
    await db.insert(DbTables.tasks, task.toMap());
    return task;
  }

  Future<void> toggleTask(TaskItem task) async {
    final db = await _dbHelper.database;
    final updated = task.copyWith(
      isCompleted: !task.isCompleted,
      updatedAt: DateTime.now(),
    );
    await db.update(
      DbTables.tasks,
      updated.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  Future<void> deleteTask(String taskId) async {
    final db = await _dbHelper.database;
    await db.delete(DbTables.tasks, where: 'id = ?', whereArgs: [taskId]);
  }

  // --- Habits ---

  Future<List<HabitItem>> getHabits(String userId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.habits,
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
    return rows.map(HabitItem.fromMap).toList();
  }

  Future<HabitItem> createHabit({
    required String userId,
    required String name,
    String frequency = 'daily',
  }) async {
    final now = DateTime.now();
    final habit = HabitItem(
      id: _uuid.v4(),
      userId: userId,
      name: name.trim(),
      frequency: frequency,
      streak: 0,
      completedToday: false,
      createdAt: now,
      updatedAt: now,
    );
    final db = await _dbHelper.database;
    await db.insert(DbTables.habits, habit.toMap());
    return habit;
  }

  Future<void> toggleHabitToday(HabitItem habit) async {
    final db = await _dbHelper.database;
    final nextDone = !habit.completedToday;
    final nextStreak =
        nextDone ? habit.streak + 1 : (habit.streak > 0 ? habit.streak - 1 : 0);
    final dateKey = DateTimeUtils.formatDateKey(DateTime.now());

    await db.transaction((txn) async {
      await txn.update(
        DbTables.habits,
        habit
            .copyWith(
              completedToday: nextDone,
              streak: nextStreak,
              updatedAt: DateTime.now(),
            )
            .toMap(),
        where: 'id = ?',
        whereArgs: [habit.id],
      );

      if (nextDone) {
        await txn.insert(
          DbTables.habitCompletions,
          {
            'id': _uuid.v4(),
            'habit_id': habit.id,
            'date_key': dateKey,
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      } else {
        await txn.delete(
          DbTables.habitCompletions,
          where: 'habit_id = ? AND date_key = ?',
          whereArgs: [habit.id, dateKey],
        );
      }
    });
  }

  Future<void> deleteHabit(String habitId) async {
    final db = await _dbHelper.database;
    await db.delete(DbTables.habits, where: 'id = ?', whereArgs: [habitId]);
  }

  // --- Focus Sessions ---

  Future<void> saveFocusSession({
    required String userId,
    required String mode,
    required int durationMinutes,
    required int distractions,
    String? notes,
  }) async {
    final record = FocusSessionRecord(
      id: _uuid.v4(),
      userId: userId,
      mode: mode,
      durationMinutes: durationMinutes,
      distractions: distractions,
      notes: notes,
      completedAt: DateTime.now(),
    );
    final db = await _dbHelper.database;
    await db.insert(DbTables.focusSessions, record.toMap());
  }

  Future<List<FocusSessionRecord>> getFocusSessions(String userId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.focusSessions,
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'completed_at DESC',
    );
    return rows.map(FocusSessionRecord.fromMap).toList();
  }
}

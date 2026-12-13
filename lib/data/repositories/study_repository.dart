import 'package:uuid/uuid.dart';

import '../local/database_helper.dart';
import '../local/tables.dart';
import '../models/study_models.dart';

/// Offline-first SQLite repository for Study Subjects, Notes, Sessions, and Exams.
class StudyRepository {
  StudyRepository(this._dbHelper);

  final DatabaseHelper _dbHelper;
  final Uuid _uuid = const Uuid();

  Future<List<StudySubject>> getSubjects(String userId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.studySubjects,
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
    return rows.map(StudySubject.fromMap).toList();
  }

  Future<StudySubject> createSubject({
    required String userId,
    required String name,
    required int colorHex,
    int totalChapters = 8,
  }) async {
    final subject = StudySubject(
      id: _uuid.v4(),
      userId: userId,
      name: name.trim(),
      colorHex: colorHex,
      chaptersDone: 0,
      totalChapters: totalChapters,
      createdAt: DateTime.now(),
    );
    final db = await _dbHelper.database;
    await db.insert(DbTables.studySubjects, subject.toMap());
    return subject;
  }

  Future<void> deleteSubject(String subjectId) async {
    final db = await _dbHelper.database;
    await db.delete(
      DbTables.studySubjects,
      where: 'id = ?',
      whereArgs: [subjectId],
    );
  }

  Future<List<StudyNote>> getNotes(String userId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.studyNotes,
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'updated_at DESC',
    );
    return rows.map(StudyNote.fromMap).toList();
  }

  Future<StudyNote> createNote({
    required String userId,
    required String title,
    required String subject,
    required String body,
  }) async {
    final note = StudyNote(
      id: _uuid.v4(),
      userId: userId,
      title: title.trim(),
      subject: subject.trim(),
      body: body.trim(),
      bookmarked: false,
      updatedAt: DateTime.now(),
    );
    final db = await _dbHelper.database;
    await db.insert(DbTables.studyNotes, note.toMap());
    return note;
  }

  Future<void> toggleNoteBookmark(StudyNote note) async {
    final db = await _dbHelper.database;
    await db.update(
      DbTables.studyNotes,
      note
          .copyWith(
            bookmarked: !note.bookmarked,
            updatedAt: DateTime.now(),
          )
          .toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  Future<List<ExamAssignment>> getExamsAssignments(String userId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbTables.examsAssignments,
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'due_date ASC',
    );
    return rows.map(ExamAssignment.fromMap).toList();
  }

  Future<ExamAssignment> createExamAssignment({
    required String userId,
    required String title,
    required String kind,
    required DateTime dueDate,
  }) async {
    final item = ExamAssignment(
      id: _uuid.v4(),
      userId: userId,
      title: title.trim(),
      kind: kind,
      dueDate: dueDate,
      completed: false,
    );
    final db = await _dbHelper.database;
    await db.insert(DbTables.examsAssignments, item.toMap());
    return item;
  }

  Future<void> toggleExamAssignment(ExamAssignment item) async {
    final db = await _dbHelper.database;
    await db.update(
      DbTables.examsAssignments,
      item.copyWith(completed: !item.completed).toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<void> saveStudySession({
    required String userId,
    required String subjectName,
    required int durationMinutes,
    String? notes,
  }) async {
    final db = await _dbHelper.database;
    await db.insert(DbTables.studySessions, {
      'id': _uuid.v4(),
      'user_id': userId,
      'subject_name': subjectName,
      'duration_minutes': durationMinutes,
      'notes': notes,
      'completed_at': DateTime.now().toIso8601String(),
    });
  }
}

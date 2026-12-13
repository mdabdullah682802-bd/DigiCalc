class StudySubject {
  const StudySubject({
    required this.id,
    required this.userId,
    required this.name,
    required this.colorHex,
    required this.chaptersDone,
    required this.totalChapters,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String name;
  final int colorHex;
  final int chaptersDone;
  final int totalChapters;
  final DateTime createdAt;

  Map<String, Object?> toMap() => {
        'id': id,
        'user_id': userId,
        'name': name,
        'color_hex': colorHex,
        'chapters_done': chaptersDone,
        'total_chapters': totalChapters,
        'created_at': createdAt.toIso8601String(),
      };

  factory StudySubject.fromMap(Map<String, Object?> map) => StudySubject(
        id: map['id']! as String,
        userId: map['user_id']! as String,
        name: map['name']! as String,
        colorHex: map['color_hex']! as int,
        chaptersDone: map['chapters_done'] as int? ?? 0,
        totalChapters: map['total_chapters'] as int? ?? 8,
        createdAt: DateTime.parse(map['created_at']! as String),
      );
}

class StudyNote {
  const StudyNote({
    required this.id,
    required this.userId,
    required this.title,
    required this.subject,
    required this.body,
    required this.bookmarked,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final String title;
  final String subject;
  final String body;
  final bool bookmarked;
  final DateTime updatedAt;

  StudyNote copyWith({
    String? title,
    String? subject,
    String? body,
    bool? bookmarked,
    DateTime? updatedAt,
  }) {
    return StudyNote(
      id: id,
      userId: userId,
      title: title ?? this.title,
      subject: subject ?? this.subject,
      body: body ?? this.body,
      bookmarked: bookmarked ?? this.bookmarked,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'user_id': userId,
        'title': title,
        'subject': subject,
        'body': body,
        'bookmarked': bookmarked ? 1 : 0,
        'updated_at': updatedAt.toIso8601String(),
      };

  factory StudyNote.fromMap(Map<String, Object?> map) => StudyNote(
        id: map['id']! as String,
        userId: map['user_id']! as String,
        title: map['title']! as String,
        subject: map['subject']! as String,
        body: map['body']! as String,
        bookmarked: (map['bookmarked'] as int? ?? 0) == 1,
        updatedAt: DateTime.parse(map['updated_at']! as String),
      );
}

class ExamAssignment {
  const ExamAssignment({
    required this.id,
    required this.userId,
    required this.title,
    required this.kind,
    required this.dueDate,
    required this.completed,
  });

  final String id;
  final String userId;
  final String title;
  final String kind;
  final DateTime dueDate;
  final bool completed;

  int get daysRemaining => dueDate.difference(DateTime.now()).inDays;

  ExamAssignment copyWith({bool? completed}) => ExamAssignment(
        id: id,
        userId: userId,
        title: title,
        kind: kind,
        dueDate: dueDate,
        completed: completed ?? this.completed,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'user_id': userId,
        'title': title,
        'kind': kind,
        'due_date': dueDate.toIso8601String(),
        'completed': completed ? 1 : 0,
      };

  factory ExamAssignment.fromMap(Map<String, Object?> map) => ExamAssignment(
        id: map['id']! as String,
        userId: map['user_id']! as String,
        title: map['title']! as String,
        kind: map['kind']! as String,
        dueDate: DateTime.parse(map['due_date']! as String),
        completed: (map['completed'] as int? ?? 0) == 1,
      );
}

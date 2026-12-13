class TaskItem {
  const TaskItem({
    required this.id,
    required this.userId,
    required this.title,
    required this.category,
    required this.priority,
    required this.isCompleted,
    required this.createdAt,
    required this.updatedAt,
    this.dueDate,
  });

  final String id;
  final String userId;
  final String title;
  final String category;
  final String priority;
  final DateTime? dueDate;
  final bool isCompleted;
  final DateTime createdAt;
  final DateTime updatedAt;

  TaskItem copyWith({
    String? title,
    String? category,
    String? priority,
    DateTime? dueDate,
    bool? isCompleted,
    DateTime? updatedAt,
  }) {
    return TaskItem(
      id: id,
      userId: userId,
      title: title ?? this.title,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'user_id': userId,
        'title': title,
        'category': category,
        'priority': priority,
        'due_date': dueDate?.toIso8601String(),
        'is_completed': isCompleted ? 1 : 0,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };

  factory TaskItem.fromMap(Map<String, Object?> map) => TaskItem(
        id: map['id']! as String,
        userId: map['user_id']! as String,
        title: map['title']! as String,
        category: map['category']! as String,
        priority: map['priority']! as String,
        dueDate: map['due_date'] != null
            ? DateTime.parse(map['due_date']! as String)
            : null,
        isCompleted: (map['is_completed'] as int? ?? 0) == 1,
        createdAt: DateTime.parse(map['created_at']! as String),
        updatedAt: DateTime.parse(map['updated_at']! as String),
      );
}

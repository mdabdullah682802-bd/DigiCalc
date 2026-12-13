class HabitItem {
  const HabitItem({
    required this.id,
    required this.userId,
    required this.name,
    required this.frequency,
    required this.streak,
    required this.completedToday,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final String name;
  final String frequency;
  final int streak;
  final bool completedToday;
  final DateTime createdAt;
  final DateTime updatedAt;

  HabitItem copyWith({
    String? name,
    String? frequency,
    int? streak,
    bool? completedToday,
    DateTime? updatedAt,
  }) {
    return HabitItem(
      id: id,
      userId: userId,
      name: name ?? this.name,
      frequency: frequency ?? this.frequency,
      streak: streak ?? this.streak,
      completedToday: completedToday ?? this.completedToday,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'user_id': userId,
        'name': name,
        'frequency': frequency,
        'streak': streak,
        'completed_today': completedToday ? 1 : 0,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };

  factory HabitItem.fromMap(Map<String, Object?> map) => HabitItem(
        id: map['id']! as String,
        userId: map['user_id']! as String,
        name: map['name']! as String,
        frequency: map['frequency'] as String? ?? 'daily',
        streak: map['streak'] as int? ?? 0,
        completedToday: (map['completed_today'] as int? ?? 0) == 1,
        createdAt: DateTime.parse(map['created_at']! as String),
        updatedAt: DateTime.parse(map['updated_at']! as String),
      );
}

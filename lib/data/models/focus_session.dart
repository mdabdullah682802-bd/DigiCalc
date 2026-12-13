class FocusSessionRecord {
  const FocusSessionRecord({
    required this.id,
    required this.userId,
    required this.mode,
    required this.durationMinutes,
    required this.distractions,
    required this.completedAt,
    this.notes,
  });

  final String id;
  final String userId;
  final String mode;
  final int durationMinutes;
  final int distractions;
  final String? notes;
  final DateTime completedAt;

  Map<String, Object?> toMap() => {
        'id': id,
        'user_id': userId,
        'mode': mode,
        'duration_minutes': durationMinutes,
        'distractions': distractions,
        'notes': notes,
        'completed_at': completedAt.toIso8601String(),
      };

  factory FocusSessionRecord.fromMap(Map<String, Object?> map) =>
      FocusSessionRecord(
        id: map['id']! as String,
        userId: map['user_id']! as String,
        mode: map['mode']! as String,
        durationMinutes: map['duration_minutes']! as int,
        distractions: map['distractions'] as int? ?? 0,
        notes: map['notes'] as String?,
        completedAt: DateTime.parse(map['completed_at']! as String),
      );
}

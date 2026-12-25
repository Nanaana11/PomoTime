class Session {
  final int? id;
  final int courseId;
  final int durationMinutes;
  final DateTime completedAt;

  const Session({
    this.id,
    required this.courseId,
    required this.durationMinutes,
    required this.completedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'course_id': courseId,
      'duration_minutes': durationMinutes,
      'completed_at': completedAt.toIso8601String(),
    };
  }

  factory Session.fromMap(Map<String, dynamic> map) {
    return Session(
      id: map['id'] as int?,
      courseId: map['course_id'] as int,
      durationMinutes: map['duration_minutes'] as int,
      completedAt: DateTime.parse(map['completed_at'] as String),
    );
  }
}

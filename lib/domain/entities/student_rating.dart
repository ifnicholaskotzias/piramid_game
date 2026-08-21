class StudentRating {
  final int? id;
  final int? studentId;
  final String criterionKey;
  final int score;

  const StudentRating({
    this.id,
    this.studentId,
    required this.criterionKey,
    required this.score,
  });

  StudentRating copyWith({
    int? id,
    int? studentId,
    String? criterionKey,
    int? score,
  }) {
    return StudentRating(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      criterionKey: criterionKey ?? this.criterionKey,
      score: score ?? this.score,
    );
  }
}

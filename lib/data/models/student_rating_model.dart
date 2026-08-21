import '../../domain/entities/student_rating.dart';

class StudentRatingMapper {
  StudentRatingMapper._();

  static StudentRating fromMap(Map<String, dynamic> map) {
    return StudentRating(
      id: map['id'] as int?,
      studentId: map['student_id'] as int?,
      criterionKey: map['criterion_key'] as String,
      score: map['score'] as int,
    );
  }

  static Map<String, dynamic> toMap(StudentRating rating, {int? studentId}) {
    return {
      if (rating.id != null) 'id': rating.id,
      if (studentId != null) 'student_id': studentId,
      'criterion_key': rating.criterionKey,
      'score': rating.score,
    };
  }
}

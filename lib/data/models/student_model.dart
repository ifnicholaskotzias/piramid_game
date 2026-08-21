import '../../domain/entities/student.dart';
import '../../domain/entities/student_rating.dart';

class StudentMapper {
  StudentMapper._();

  static Student fromMap(Map<String, dynamic> map, List<StudentRating> ratings) {
    return Student(
      id: map['id'] as int?,
      name: map['name'] as String,
      course: map['course'] as String,
      classYear: map['class_year'] as int,
      nickname: map['nickname'] as String?,
      birthDate: DateTime.parse(map['birth_date'] as String),
      ratings: ratings,
      totalScore: map['total_score'] as int,
    );
  }

  static Map<String, dynamic> toMap(Student student) {
    return {
      if (student.id != null) 'id': student.id,
      'name': student.name,
      'course': student.course,
      'class_year': student.classYear,
      'nickname': student.nickname,
      'birth_date': student.birthDate.toIso8601String(),
      'total_score': student.totalScore,
    };
  }
}

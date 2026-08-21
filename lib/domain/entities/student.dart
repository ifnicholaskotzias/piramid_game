import 'student_rating.dart';

class Student {
  final int? id;
  final String name;
  final String course;
  final int classYear;
  final String? nickname;
  final DateTime birthDate;
  final List<StudentRating> ratings;

  final int totalScore;

  const Student({
    this.id,
    required this.name,
    required this.course,
    required this.classYear,
    this.nickname,
    required this.birthDate,
    required this.ratings,
    required this.totalScore,
  });

  Student copyWith({
    int? id,
    String? name,
    String? course,
    int? classYear,
    String? nickname,
    DateTime? birthDate,
    List<StudentRating>? ratings,
    int? totalScore,
  }) {
    return Student(
      id: id ?? this.id,
      name: name ?? this.name,
      course: course ?? this.course,
      classYear: classYear ?? this.classYear,
      nickname: nickname ?? this.nickname,
      birthDate: birthDate ?? this.birthDate,
      ratings: ratings ?? this.ratings,
      totalScore: totalScore ?? this.totalScore,
    );
  }
}

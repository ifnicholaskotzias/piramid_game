import '../entities/student_rating.dart';

class ScoreCalculator {
  ScoreCalculator._();

  static int calculateTotalScore(List<StudentRating> ratings) {
    return ratings.fold<int>(0, (sum, rating) => sum + rating.score);
  }
}

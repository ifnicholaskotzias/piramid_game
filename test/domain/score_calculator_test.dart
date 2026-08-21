import 'package:flutter_test/flutter_test.dart';
import 'package:piramid_game_ifpr/domain/entities/student_rating.dart';
import 'package:piramid_game_ifpr/domain/utils/score_calculator.dart';

void main() {
  group('ScoreCalculator (Nível Lenda)', () {
    test('soma corretamente as notas de 15 critérios', () {
      final ratings = List.generate(
        15,
        (i) => StudentRating(criterionKey: 'criterio_$i', score: 4),
      );
      expect(ScoreCalculator.calculateTotalScore(ratings), 60);
    });

    test('pontuação mínima é 15 quando todas as notas são 1', () {
      final ratings = List.generate(
        15,
        (i) => StudentRating(criterionKey: 'c$i', score: 1),
      );
      expect(ScoreCalculator.calculateTotalScore(ratings), 15);
    });

    test('pontuação máxima é 75 quando todas as notas são 5', () {
      final ratings = List.generate(
        15,
        (i) => StudentRating(criterionKey: 'c$i', score: 5),
      );
      expect(ScoreCalculator.calculateTotalScore(ratings), 75);
    });

    test('reproduz o exemplo de referência do prompt (João Pedro = 58 pontos)', () {
      final scores = [4, 3, 5, 4, 4, 5, 3, 4, 5, 2, 4, 3, 4, 5, 3];
      final ratings = [
        for (var i = 0; i < scores.length; i++)
          StudentRating(criterionKey: 'criterio_$i', score: scores[i]),
      ];
      expect(ScoreCalculator.calculateTotalScore(ratings), 58);
    });

    test('lista vazia resulta em pontuação zero', () {
      expect(ScoreCalculator.calculateTotalScore(const []), 0);
    });
  });
}

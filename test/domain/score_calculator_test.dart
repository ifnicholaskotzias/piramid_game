import 'package:flutter_test/flutter_test.dart';
import 'package:piramid_game_ifpr/core/constants/app_criteria.dart';
import 'package:piramid_game_ifpr/domain/utils/score_calculator.dart';

import '../helpers/fakes.dart';

void main() {
  group('ScoreCalculator', () {
    test('mínimo é 15 e máximo é 75', () {
      expect(ScoreCalculator.calculateTotalScore(notasUniformes(1)), 15);
      expect(ScoreCalculator.calculateTotalScore(notasUniformes(5)), 75);
      expect(AppCriteria.minTotalScore, 15);
      expect(AppCriteria.maxTotalScore, 75);
    });

    test('exemplo da especificação (João Pedro = 58 pontos)', () {
      final notas = {
        'resenha': 4,
        'presencaVip': 3,
        'aura': 5,
        'modoParceiro': 4,
        'carismaNatural': 4,
        'humorDeMilhoes': 5,
        'energiaDeGrupo': 3,
        'criatividadeCaotica': 4,
        'modoAtleta': 5,
        'talentoDePalco': 2,
        'dripEscolar': 4,
        'coracaoDeDorama': 3,
        'queridinhoProfessores': 4,
        'cerebroTurbo': 5,
        'caosControlado': 3,
      };
      expect(notas.length, AppCriteria.totalCriteria);
      expect(ScoreCalculator.calculateTotalScore(notas), 58);
    });

    test('são 15 critérios com chaves únicas', () {
      expect(AppCriteria.all.length, 15);
      expect(AppCriteria.keys.toSet().length, 15);
    });
  });
}

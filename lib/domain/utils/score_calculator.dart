class ScoreCalculator {
  ScoreCalculator._();

  static int calculateTotalScore(Map<String, int> notas) {
    return notas.values.fold<int>(0, (sum, nota) => sum + nota);
  }
}

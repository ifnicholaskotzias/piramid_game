class AppYears {
  AppYears._();

  static const int minYear = 1998;
  static const int maxYear = 2026;

  static List<int> get all => [for (var y = minYear; y <= maxYear; y++) y];
}

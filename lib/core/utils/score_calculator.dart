class ScoreCalculator {
  /// Рассчитывает Energy Score по формуле из ТЗ
  static int calculate({
    required int? lastEnergy,
    required int boostersWeight,
    required int drainersWeight,
  }) {
    if (lastEnergy == null) return 50; // Дефолт, если check-in ещё не было
    
    final base = lastEnergy * 20; // 1-5 -> 20-100
    final delta = (boostersWeight - drainersWeight) * 5;
    final score = base + delta;
    
    return score.clamp(0, 100);
  }
}
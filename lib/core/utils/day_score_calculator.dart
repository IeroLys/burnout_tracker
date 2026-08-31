import '../../data/models/check_in.dart';
import '../../data/models/activity_instance.dart';
import '../../data/models/activity_type.dart';
import 'score_calculator.dart';

class DayScore {
  final DateTime date;
  final int score;
  final int? lastEnergy;
  final int boostersWeight;
  final int drainersWeight;

  DayScore({
    required this.date,
    required this.score,
    this.lastEnergy,
    required this.boostersWeight,
    required this.drainersWeight,
  });
}

class DayScoreCalculator {
  /// Рассчитывает Energy Score для конкретного дня
  static DayScore calculate({
    required DateTime date,
    required List<CheckIn> checkIns,
    required List<ActivityInstance> activities,
  }) {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    // Check-in'ы за этот день
    final dayCheckIns = checkIns.where((c) =>
      c.timestamp.isAfter(startOfDay.subtract(const Duration(seconds: 1))) &&
      c.timestamp.isBefore(endOfDay)
    ).toList()..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    // Активности за этот день
    final dayActivities = activities.where((a) =>
      a.timestamp.isAfter(startOfDay.subtract(const Duration(seconds: 1))) &&
      a.timestamp.isBefore(endOfDay)
    ).toList();

    // Последний check-in дня (для base)
    final lastEnergy = dayCheckIns.isNotEmpty ? dayCheckIns.last.energy : null;

    // Веса бустеров и дрейнеров
    int boostersWeight = 0;
    int drainersWeight = 0;
    for (final a in dayActivities) {
      if (a.type == ActivityType.booster) {
        boostersWeight += a.weight;
      } else {
        drainersWeight += a.weight;
      }
    }

    final score = ScoreCalculator.calculate(
      lastEnergy: lastEnergy,
      boostersWeight: boostersWeight,
      drainersWeight: drainersWeight,
    );

    return DayScore(
      date: startOfDay,
      score: score,
      lastEnergy: lastEnergy,
      boostersWeight: boostersWeight,
      drainersWeight: drainersWeight,
    );
  }

  /// Рассчитывает Score для диапазона дней
  static List<DayScore> calculateRange({
    required DateTime from,
    required DateTime to,
    required List<CheckIn> checkIns,
    required List<ActivityInstance> activities,
  }) {
    final List<DayScore> results = [];
    var current = DateTime(from.year, from.month, from.day);
    final end = DateTime(to.year, to.month, to.day);

    while (!current.isAfter(end)) {
      results.add(calculate(
        date: current,
        checkIns: checkIns,
        activities: activities,
      ));
      current = current.add(const Duration(days: 1));
    }
    return results;
  }
}
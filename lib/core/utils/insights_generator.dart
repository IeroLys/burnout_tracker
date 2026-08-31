import 'package:burnout_tracker/data/models/activity_instance.dart';
import 'package:burnout_tracker/data/models/activity_type.dart';
import 'package:burnout_tracker/data/models/check_in.dart';
import 'package:easy_localization/easy_localization.dart';


class Insight {
  final String text;
  final String icon; // emoji или название иконки

  Insight({required this.text, this.icon = '💡'});
}

class InsightsGenerator {
  static List<Insight> generate({
    required List<CheckIn> checkIns,
    required List<ActivityInstance> activities,
  }) {
    final List<Insight> insights = [];

    if (checkIns.isEmpty && activities.isEmpty) return insights;

    // 1. Топ бустер
    final boosterCounts = <String, int>{};
    final drainerCounts = <String, int>{};
    for (final a in activities) {
      if (a.type == ActivityType.booster) {
        boosterCounts[a.name] = (boosterCounts[a.name] ?? 0) + 1;
      } else {
        drainerCounts[a.name] = (drainerCounts[a.name] ?? 0) + 1;
      }
    }

    if (boosterCounts.isNotEmpty) {
      final top = boosterCounts.entries.reduce((a, b) => a.value > b.value ? a : b);
      insights.add(Insight(
        text: 'statistics.insight_top_booster'.tr(namedArgs: {'name': top.key}),
        icon: '🔋',
      ));
    }

    if (drainerCounts.isNotEmpty) {
      final top = drainerCounts.entries.reduce((a, b) => a.value > b.value ? a : b);
      insights.add(Insight(
        text: 'statistics.insight_top_drainer'.tr(namedArgs: {'name': top.key}),
        icon: '🔋',
      ));
    }

    // 2. Паттерн "после X энергия повышается/падает"
    final sortedActivities = [...activities]..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    final sortedCheckIns = [...checkIns]..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    for (final activity in sortedActivities) {
      final before = sortedCheckIns.where((c) =>
        c.timestamp.isBefore(activity.timestamp) &&
        c.timestamp.isAfter(activity.timestamp.subtract(const Duration(hours: 1)))
      );
      final after = sortedCheckIns.where((c) =>
        c.timestamp.isAfter(activity.timestamp) &&
        c.timestamp.isBefore(activity.timestamp.add(const Duration(hours: 1)))
      );

      if (before.isNotEmpty && after.isNotEmpty) {
        final avgBefore = before.map((c) => c.energy).reduce((a, b) => a + b) / before.length;
        final avgAfter = after.map((c) => c.energy).reduce((a, b) => a + b) / after.length;
        final diff = avgAfter - avgBefore;

        if (diff >= 0.5) {
          insights.add(Insight(
            text: 'statistics.insight_energy_up'.tr(namedArgs: {'activity': activity.name}),
            icon: '⚡',
          ));
        } else if (diff <= -0.5) {
          insights.add(Insight(
            text: 'statistics.insight_energy_down'.tr(namedArgs: {'activity': activity.name}),
            icon: '📉',
          ));
        }
      }
    }

    // 3. Энергия обычно ниже после 20:00
    final before20 = sortedCheckIns.where((c) => c.timestamp.hour < 20);
    final after20 = sortedCheckIns.where((c) => c.timestamp.hour >= 20);
    if (before20.length >= 2 && after20.length >= 2) {
      final avgBefore = before20.map((c) => c.energy).reduce((a, b) => a + b) / before20.length;
      final avgAfter = after20.map((c) => c.energy).reduce((a, b) => a + b) / after20.length;
      if (avgAfter < avgBefore - 0.3) {
        insights.add(Insight(
          text: 'statistics.insight_evening_drop'.tr(),
          icon: '🌙',
        ));
      }
    }

    // 4. Средний уровень энергии
    if (sortedCheckIns.isNotEmpty) {
      final avg = sortedCheckIns.map((c) => c.energy).reduce((a, b) => a + b) / sortedCheckIns.length;
      insights.add(Insight(
        text: 'statistics.insight_avg_energy'.tr(namedArgs: {'value': avg.toStringAsFixed(1)}),
        icon: '⚡',
      ));
    }

    // 5. Средний баланс
    if (activities.isNotEmpty) {
      int b = 0, d = 0;
      for (final a in activities) {
        if (a.type == ActivityType.booster) {
          b++;
        } else {
          d++;
        }
      }
      insights.add(Insight(
        text: 'statistics.insight_balance'.tr(namedArgs: {'b': '$b', 'd': '$d'}),
        icon: '⚖️',
      ));
    }

    // Ограничим до 5 самых интересных
    return insights.take(5).toList();
  }
}
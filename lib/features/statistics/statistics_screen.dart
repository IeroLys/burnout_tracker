import 'package:burnout_tracker/features/checkin/edit_checkin_modal.dart';
import 'package:burnout_tracker/widgets/action_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import '../../core/providers/repositories_provider.dart';
import '../../core/utils/day_score_calculator.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/insights_generator.dart';
import '../../data/models/check_in.dart';
import '../../widgets/score_line_chart.dart';
import '../../widgets/balance_bar_chart.dart';
import '../../widgets/insight_card.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  final List<int> _daysOptions = [7, 30, -1]; // -1 = всё время

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final borderColor = isDark ? Colors.white24 : Colors.black;
    final activeTabBg = isDark ? const Color(0xFF2C2C2C) : const Color(0xFFF5F5DC);
    final textColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            // === Кастомные табы (как в HTML) ===
            Container(
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: borderColor, width: 1)),
              ),
              child: Row(
                children: List.generate(3, (index) {
                  final isActive = _currentIndex == index;
                  final labels = [
                    'statistics.week'.tr(),
                    'statistics.month'.tr(),
                    'statistics.all_time'.tr(),
                  ];
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _currentIndex = index),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        decoration: BoxDecoration(
                          color: isActive ? activeTabBg : Colors.transparent,
                          border: Border(
                            right: index < 2 ? BorderSide(color: borderColor, width: 1) : BorderSide.none,
                          ),
                        ),
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              labels[index],
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                                color: textColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),

            // === Контент ===
            Expanded(
              child: PeriodView(days: _daysOptions[_currentIndex]),
            ),
          ],
        ),
      ),
    );
  }
}

class PeriodView extends StatelessWidget {
  final int days;

  const PeriodView({super.key, required this.days});

  @override
  Widget build(BuildContext context) {
    final repos = context.watch<RepositoriesProvider>();
    final allCheckIns = repos.checkInRepo.getAll();
    final allActivities = repos.activityRepo.getAll();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sectionBg = isDark ? const Color(0xFF2C2C2C) : const Color(0xFFF5F5DC);
    final borderColor = isDark ? Colors.white24 : Colors.black;
    final textColor = isDark ? Colors.white : Colors.black;
    final bgColor = isDark ? const Color(0xFF121212) : Colors.white;

    if (allCheckIns.isEmpty && allActivities.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'statistics.no_data'.tr(),
            style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final now = DateTime.now();
    final DateTime from;
    if (days == -1) {
      final earliest = _earliestDate(allCheckIns, allActivities);
      from = earliest ?? now.subtract(const Duration(days: 30));
    } else {
      from = now.subtract(Duration(days: days - 1));
    }

    final scores = DayScoreCalculator.calculateRange(
      from: from,
      to: now,
      checkIns: allCheckIns,
      activities: allActivities,
    );

    final labels = _generateLabels(scores, days);

    final checkInsInRange = allCheckIns.where((c) => !c.timestamp.isBefore(from)).toList();
    final activitiesInRange = allActivities.where((a) => !a.timestamp.isBefore(from)).toList();
    final insights = InsightsGenerator.generate(
      checkIns: checkInsInRange,
      activities: activitiesInRange,
    );

    final lastCheckIns = allCheckIns.take(5).toList();

    return Container(
      color: bgColor,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // === Секция: Energy Score ===
            _buildSection(
              title: 'statistics.energy_score'.tr(),
              borderColor: borderColor,
              sectionBg: sectionBg,
              textColor: textColor,
              child: ScoreLineChart(scores: scores, labels: labels),
            ),
            const SizedBox(height: 20),

            // === Секция: Boosters / Drainers ===
            _buildSection(
              title: 'statistics.boosters_drainers'.tr(),
              borderColor: borderColor,
              sectionBg: sectionBg,
              textColor: textColor,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _legendDot(color: const Color(0xFFB8E0D2), label: 'B', textColor: textColor),
                      const SizedBox(width: 12),
                      _legendDot(color: const Color(0xFFF4C2C2), label: 'D', textColor: textColor),
                    ],
                  ),
                  const SizedBox(height: 10),
                  BalanceBarChart(scores: scores, labels: labels),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // === Секция: Инсайты ===
            if (insights.isNotEmpty) ...[
              _buildSection(
                title: 'statistics.insights'.tr(),
                borderColor: borderColor,
                sectionBg: sectionBg,
                textColor: textColor,
                child: Column(
                  children: insights.map((i) => InsightCard(insight: i)).toList(),
                ),
              ),
              const SizedBox(height: 20),
            ],

            // === Секция: Последние Check-in'ы ===
            _buildSection(
              title: 'statistics.last_checkins'.tr(),
              borderColor: borderColor,
              sectionBg: sectionBg,
              textColor: textColor,
              child: Column(
                children: lastCheckIns.map((c) => _buildCheckInItem(context, c, borderColor, textColor)).toList(),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  // === Универсальная секция с пастельным фоном и чёрной рамкой ===
  Widget _buildSection({
    required String title,
    required Color borderColor,
    required Color sectionBg,
    required Color textColor,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: sectionBg,
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
              color: textColor,
            ),
          ),
          const SizedBox(height: 15),
          child,
        ],
      ),
    );
  }

  Widget _legendDot({required Color color, required String label, required Color textColor}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textColor)),
      ],
    );
  }

    Widget _buildCheckInItem(BuildContext context, CheckIn c, Color borderColor, Color textColor) {
    final sleepStr = c.sleep != null ? ' 😴${c.sleep}' : '';
    return GestureDetector(
      onTap: () => _showCheckInActions(context, c),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: textColor == Colors.white ? const Color(0xFF1E1E1E) : Colors.white,
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Row(
          children: [
            Text(
              '${formatDate(c.timestamp)} ${formatTime(c.timestamp)}',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '⚡${c.energy} 😊${c.mood}$sleepStr',
                style: const TextStyle(fontSize: 14),
                textAlign: TextAlign.right,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ✅ Модалка действий для check-in
  void _showCheckInActions(BuildContext context, CheckIn checkIn) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF121212) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.zero),
        side: BorderSide(color: Colors.black, width: 1),
      ),
      builder: (context) => ActionBottomSheet(
        title: '${formatDate(checkIn.timestamp)} ${formatTime(checkIn.timestamp)}',
        onEdit: () => _openEditCheckInModal(context, checkIn),
        onDelete: () => _confirmDeleteCheckIn(context, checkIn),
      ),
    );
  }

    void _openEditCheckInModal(BuildContext context, CheckIn checkIn) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF121212) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.zero),
        side: BorderSide(color: Colors.black, width: 1),
      ),
      builder: (context) => EditCheckInModal(checkIn: checkIn),
    );
  }

  // ✅ Подтверждение удаления check-in
  void _confirmDeleteCheckIn(BuildContext context, CheckIn checkIn) {
    showDialog(
      context: context,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          title: const Text('Удалить check-in?', style: TextStyle(color: Colors.black)),
          content: Text(
            '${formatDate(checkIn.timestamp)} ${formatTime(checkIn.timestamp)}\n⚡${checkIn.energy} 😊${checkIn.mood}',
            style: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Отмена'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                context.read<RepositoriesProvider>().checkInRepo.delete(checkIn.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Check-in удалён'), backgroundColor: Colors.black87),
                );
              },
              child: const Text('Удалить', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  DateTime? _earliestDate(List<CheckIn> checkIns, List<dynamic> activities) {
    DateTime? earliest;
    for (final c in checkIns) {
      if (earliest == null || c.timestamp.isBefore(earliest)) earliest = c.timestamp;
    }
    for (final a in activities) {
      if (earliest == null || a.timestamp.isBefore(earliest)) earliest = a.timestamp;
    }
    return earliest;
  }

  List<String> _generateLabels(List<DayScore> scores, int days) {
    if (days == 7) {
      const weekdays = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];
      return scores.map((s) {
        final wd = s.date.weekday;
        return weekdays[wd - 1];
      }).toList();
    } else if (days == 30) {
      return scores.map((s) => '${s.date.day}').toList();
    } else {
      return scores.asMap().entries.map((e) {
        if (e.key % 7 == 0) return formatDate(e.value.date);
        return '';
      }).toList();
    }
  }
}
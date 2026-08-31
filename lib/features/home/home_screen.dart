import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import '../../core/providers/repositories_provider.dart';
import '../../core/providers/navigation_provider.dart';
import '../../core/utils/score_calculator.dart';
import '../../core/utils/score_color.dart';
import '../../data/models/activity_type.dart';
import '../checkin/checkin_modal.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openCheckIn(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.zero), // Строгий верхний край
        side: BorderSide(color: Colors.black, width: 1), // Чёрная рамка сверху
      ),
      builder: (context) => const CheckInModal(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repos = context.watch<RepositoriesProvider>();
    final lastCheckIn = repos.checkInRepo.getLast();
    final todayActivities = repos.activityRepo.getForDate(DateTime.now());

    int boostersWeight = 0;
    int drainersWeight = 0;
    for (final activity in todayActivities) {
      if (activity.type == ActivityType.booster) {
        boostersWeight += activity.weight;
      } else {
        drainersWeight += activity.weight;
      }
    }

    final score = ScoreCalculator.calculate(
      lastEnergy: lastCheckIn?.energy,
      boostersWeight: boostersWeight,
      drainersWeight: drainersWeight,
    );

    final scoreColor = getScoreColor(score);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? Colors.white24 : Colors.black;
    final sectionBgColor = isDark ? const Color(0xFF2C2C2C) : const Color(0xFFF5F5DC);
    final textColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 40.0),
            child: Column(
              children: [
                // === Energy Score Section ===
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
                  decoration: BoxDecoration(
                    border: Border.all(color: borderColor, width: 1),
                    color: sectionBgColor,
                  ),
                  child: Column(
                    children: [
                      Text(
                        'home.energy_score'.tr().toUpperCase(),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 1,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: borderColor, width: 3),
                          color: scoreColor, // Динамический пастельный цвет
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$score',
                              style: TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                                height: 1,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              '/100',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                                color: textColor.withOpacity(0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 40),

                // === Buttons Section ===
                Column(
                  children: [
                    _buildActionButton(
                      context: context,
                      text: 'home.check_in'.tr(),
                      icon: Icons.fact_check_outlined,
                      onPressed: () => _openCheckIn(context),
                      bgColor: sectionBgColor,
                      borderColor: borderColor,
                      textColor: textColor,
                    ),
                    const SizedBox(height: 15),
                    _buildActionButton(
                      context: context,
                      text: 'home.add_activity'.tr(),
                      icon: Icons.bolt_outlined,
                      onPressed: () {
                        // ✅ Перенос на вкладку Activities (индекс 1)
                        context.read<NavigationProvider>().setIndex(1);
                      },
                      bgColor: sectionBgColor,
                      borderColor: borderColor,
                      textColor: textColor,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required BuildContext context,
    required String text,
    required IconData icon,
    required VoidCallback onPressed,
    required Color bgColor,
    required Color borderColor,
    required Color textColor,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          border: Border.all(color: borderColor, width: 1),
          color: bgColor,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: textColor),
            const SizedBox(width: 8),
            Text(
              text,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
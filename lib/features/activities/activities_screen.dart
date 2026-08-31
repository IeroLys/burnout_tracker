// ignore_for_file: curly_braces_in_flow_control_structures

import 'package:burnout_tracker/features/activities/edit_activity_modal.dart';
import 'package:burnout_tracker/features/activities/edit_preset_modal.dart';
import 'package:burnout_tracker/widgets/action_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import '../../core/providers/repositories_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../data/models/activity_type.dart';
import '../../data/models/activity_instance.dart';
import 'add_activity_modal.dart';

class ActivitiesScreen extends StatefulWidget {
  const ActivitiesScreen({super.key});

  @override
  State<ActivitiesScreen> createState() => _ActivitiesScreenState();
}

class _ActivitiesScreenState extends State<ActivitiesScreen> {
  ActivityType _activeFilter = ActivityType.booster;

  @override
  Widget build(BuildContext context) {
    final repos = context.watch<RepositoriesProvider>();
    final today = DateTime.now();
    final todayActivities = repos.activityRepo.getForDate(today);

    // 🎨 Динамические цвета для светлой и тёмной темы
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? Colors.white24 : Colors.black;
    final bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final sectionBg = isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF5F5DC);
    final itemBg = isDark ? const Color(0xFF2C2C2C) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;
    final subTextColor = isDark ? Colors.white70 : Colors.black54;

    // Подсчет баланса за сегодня
    int boostersWeight = 0;
    int drainersWeight = 0;
    for (final a in todayActivities) {
      if (a.type == ActivityType.booster) {
        boostersWeight += a.weight;
      } else {
        drainersWeight += a.weight;
      }
    }
    final diff = boostersWeight - drainersWeight;
    final total = boostersWeight + drainersWeight;
    
    final bPercent = total == 0 ? 0.5 : boostersWeight / total;
    final dPercent = total == 0 ? 0.5 : drainersWeight / total;

    final presets = _activeFilter == ActivityType.booster 
        ? repos.presetRepo.getBoosters() 
        : repos.presetRepo.getDrainers();
        
    final todaysActivities = List<ActivityInstance>.from(todayActivities)
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- HEADER ---
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'activities.title'.tr(),
                              style: TextStyle(
                                fontSize: 28, 
                                fontWeight: FontWeight.bold,
                                height: 1.0,
                                color: textColor,
                              ),
                              maxLines: 1,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'activities.subtitle'.tr(), 
                            style: TextStyle(fontSize: 12, color: subTextColor, height: 1.4)
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Balance Card
                    Container(
                      width: 130,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        border: Border.all(color: borderColor, width: 1),
                        color: sectionBg,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'activities.todays_balance'.tr().toUpperCase(), 
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1, color: textColor),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6),
                          Container(
                            height: 8,
                            decoration: BoxDecoration(
                              border: Border.all(color: borderColor, width: 1),
                              color: itemBg,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: (bPercent * 100).round() == 0 ? 1 : (bPercent * 100).round(), 
                                  child: Container(color: AppColors.pastelGreen),
                                ),
                                Expanded(
                                  flex: (dPercent * 100).round() == 0 ? 1 : (dPercent * 100).round(), 
                                  child: Container(color: AppColors.pastelPink),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${diff > 0 ? '+' : ''}$diff (${boostersWeight}B / ${drainersWeight}D)', 
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textColor),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // --- FILTER TABS ---
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(border: Border.all(color: borderColor, width: 1)),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _activeFilter = ActivityType.booster),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            // 🌙 Приглушённые цвета для тёмной темы
                            color: _activeFilter == ActivityType.booster 
                                ? (isDark ? const Color(0xFF1B3A2F) : const Color(0xFFE8F5E9)) 
                                : itemBg,
                            border: Border(
                              right: BorderSide(color: borderColor, width: 1)
                            ),
                          ),
                          child: Center(
                            child: Text(
                              'activities.boosters_tab'.tr(), 
                              style: TextStyle(
                                fontWeight: _activeFilter == ActivityType.booster ? FontWeight.bold : FontWeight.w500, 
                                fontSize: 14,
                                color: textColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _activeFilter = ActivityType.drainer),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: _activeFilter == ActivityType.drainer 
                                ? (isDark ? const Color(0xFF3A1B1B) : const Color(0xFFFFEBEE)) 
                                : itemBg,
                          ),
                          child: Center(
                            child: Text(
                              'activities.drainers_tab'.tr(), 
                              style: TextStyle(
                                fontWeight: _activeFilter == ActivityType.drainer ? FontWeight.bold : FontWeight.w500, 
                                fontSize: 14,
                                color: textColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 16),

              // --- CONTENT ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Presets Section
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: borderColor, width: 1),
                        color: sectionBg,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _activeFilter == ActivityType.booster ? 'activities.boosters_tab'.tr() : 'activities.drainers_tab'.tr(), 
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor)
                              ),
                              GestureDetector(
                                onTap: () => _openAddModal(context, null),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: borderColor, width: 1),
                                    color: itemBg,
                                  ),
                                  child: Text('activities.custom'.tr(), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: textColor)),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          GridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisCount: 3,
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                            childAspectRatio: 0.7,
                            children: presets.map((p) => _buildPresetCard(context, p, borderColor, itemBg, textColor)).toList(),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Today's Activities Section
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: borderColor, width: 1),
                        color: sectionBg,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('activities.todays_activities'.tr(), style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor)),
                          const SizedBox(height: 4),
                          Text('${todaysActivities.length} ${'activities.logged_count'.tr()}', 
                            style: TextStyle(fontSize: 11, color: subTextColor)),
                          const SizedBox(height: 12),
                          
                          if (todaysActivities.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              child: Center(
                                child: Text(
                                  'activities.empty_today'.tr(), 
                                  style: TextStyle(color: subTextColor, fontSize: 14, fontWeight: FontWeight.w500),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            )
                          else
                            ...todaysActivities.map((a) => _buildActivityItem(context, a, borderColor, itemBg, textColor, subTextColor)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPresetCard(BuildContext context, dynamic preset, Color borderColor, Color itemBg, Color textColor) {
    final isBooster = preset.type == ActivityType.booster;
    final iconColor = isBooster ? AppColors.pastelGreen : AppColors.pastelPink;
    
    String emoji = preset.emoji ?? _getDefaultEmoji(preset.name);

    return GestureDetector(
      onTap: () => _openAddModal(context, preset),
      onLongPress: () => _showPresetActions(context, preset),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: borderColor, width: 1),
          color: itemBg,
        ),
        padding: const EdgeInsets.all(6),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                border: Border.all(color: borderColor, width: 1),
                color: iconColor,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(emoji, style: const TextStyle(fontSize: 14)),
              ),
            ),
            const SizedBox(height: 4),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  preset.name,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    height: 1.1,
                    color: textColor,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPresetActions(BuildContext context, dynamic preset) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.zero),
        side: BorderSide(color: isDark ? Colors.white24 : Colors.black, width: 1),
      ),
      builder: (context) => ActionBottomSheet(
        title: preset.name,
        showDelete: !preset.isDefault,
        onEdit: () => _openEditPresetModal(context, preset),
        onDelete: () => _confirmDeletePreset(context, preset),
      ),
    );
  }

  void _openEditPresetModal(BuildContext context, dynamic preset) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.zero),
        side: BorderSide(color: isDark ? Colors.white24 : Colors.black, width: 1),
      ),
      builder: (context) => EditPresetModal(preset: preset),
    );
  }

  void _confirmDeletePreset(BuildContext context, dynamic preset) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          title: Text('Удалить "${preset.name}"?', style: TextStyle(color: isDark ? Colors.white : Colors.black)),
          content: Text('Это действие нельзя отменить.', style: TextStyle(color: isDark ? Colors.white70 : Colors.black54)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Отмена', style: TextStyle(color: isDark ? Colors.white70 : Colors.black54)),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                context.read<RepositoriesProvider>().presetRepo.delete(preset.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('"${preset.name}" удалён'), backgroundColor: Colors.black87),
                );
              },
              child: const Text('Удалить', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  String _getDefaultEmoji(String name) {
    final nameLower = name.toLowerCase();
    if (nameLower.contains('сон') || nameLower.contains('sleep')) return '😴';
    if (nameLower.contains('прогулк') || nameLower.contains('walk')) return '🚶';
    if (nameLower.contains('хобби') || nameLower.contains('творч')) return '🎨';
    if (nameLower.contains('соц') || nameLower.contains('social')) return '📱';
    if (nameLower.contains('работ') || nameLower.contains('work')) return '💼';
    if (nameLower.contains('медит') || nameLower.contains('medit')) return '🧘';
    if (nameLower.contains('разговор') || nameLower.contains('быт')) return '💬';
    return '💡';
  }

  Widget _buildActivityItem(BuildContext context, ActivityInstance activity, Color borderColor, Color itemBg, Color textColor, Color subTextColor) {
    final isBooster = activity.type == ActivityType.booster;
    final leftBorderColor = isBooster ? const Color(0xFF4CAF50) : const Color(0xFFF44336);
    final iconColor = isBooster ? AppColors.pastelGreen : AppColors.pastelPink;
    final emoji = isBooster ? '💚' : '💔';

    return GestureDetector(
      onLongPress: () => _showActivityActions(context, activity),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: itemBg,
          border: Border(
            left: BorderSide(color: leftBorderColor, width: 4),
            top: BorderSide(color: borderColor, width: 1),
            right: BorderSide(color: borderColor, width: 1),
            bottom: BorderSide(color: borderColor, width: 1),
          ),
        ),
        child: Row(
          children: [
            Text(formatTime(activity.timestamp), style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, fontFamily: 'monospace', color: textColor)),
            const SizedBox(width: 12),
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                border: Border.all(color: borderColor, width: 1),
                color: iconColor,
                shape: BoxShape.circle,
              ),
              child: Center(child: Text(emoji, style: const TextStyle(fontSize: 14))),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(activity.name, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textColor)),
                  Text(
                    isBooster ? 'activity.booster'.tr().toLowerCase() : 'activity.drainer'.tr().toLowerCase(), 
                    style: TextStyle(fontSize: 11, color: subTextColor)
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () async {
                final repos = context.read<RepositoriesProvider>();
                await repos.activityRepo.delete(activity.id);
              },
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  border: Border.all(color: borderColor, width: 1),
                  color: itemBg,
                  shape: BoxShape.circle,
                ),
                child: const Center(child: Text('×', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.red))),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showActivityActions(BuildContext context, ActivityInstance activity) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.zero),
        side: BorderSide(color: isDark ? Colors.white24 : Colors.black, width: 1),
      ),
      builder: (context) => ActionBottomSheet(
        title: activity.name,
        onEdit: () => _openEditActivityModal(context, activity),
        onDelete: () => _confirmDeleteActivity(context, activity),
      ),
    );
  }

  void _openEditActivityModal(BuildContext context, ActivityInstance activity) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.zero),
        side: BorderSide(color: isDark ? Colors.white24 : Colors.black, width: 1),
      ),
      builder: (context) => EditActivityModal(activity: activity),
    );
  }

  void _confirmDeleteActivity(BuildContext context, ActivityInstance activity) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          title: Text('Удалить "${activity.name}"?', style: TextStyle(color: isDark ? Colors.white : Colors.black)),
          content: Text('Это действие нельзя отменить.', style: TextStyle(color: isDark ? Colors.white70 : Colors.black54)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Отмена', style: TextStyle(color: isDark ? Colors.white70 : Colors.black54)),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                context.read<RepositoriesProvider>().activityRepo.delete(activity.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('"${activity.name}" удалена'), backgroundColor: Colors.black87),
                );
              },
              child: const Text('Удалить', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  void _openAddModal(BuildContext context, dynamic preset) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.zero),
        side: BorderSide(color: isDark ? Colors.white24 : Colors.black, width: 1),
      ),
      builder: (context) => AddActivityModal(preset: preset),
    );
  }
}
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/providers/repositories_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/activity_type.dart';
import '../../data/models/activity_instance.dart';

class EditActivityModal extends StatefulWidget {
  final ActivityInstance activity;

  const EditActivityModal({super.key, required this.activity});

  @override
  State<EditActivityModal> createState() => _EditActivityModalState();
}

class _EditActivityModalState extends State<EditActivityModal> {
  late ActivityType _type;
  late int _weight;

  @override
  void initState() {
    super.initState();
    _type = widget.activity.type;
    _weight = widget.activity.weight;
  }

  void _save() {
    final repos = context.read<RepositoriesProvider>();
    final updatedActivity = ActivityInstance(
      id: widget.activity.id,
      timestamp: widget.activity.timestamp,
      name: widget.activity.name,
      typeIndex: _type.index,
      weight: _weight,
      presetId: widget.activity.presetId,
    );

    repos.activityRepo.update(updatedActivity);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? Colors.white24 : Colors.black;
    final itemBg = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;
    final themeColor = _type == ActivityType.booster ? AppColors.pastelGreen : AppColors.pastelPink;
    final bottomPadding = MediaQuery.of(context).padding.bottom + 16.0;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomPadding, left: 20, right: 20, top: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(widget.activity.name.toUpperCase(), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 1, color: textColor)),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(border: Border.all(color: borderColor, width: 1)),
                  child: const Icon(Icons.close, size: 16, color: Colors.black),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          Text('ТИП', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1, color: textColor)),
          const SizedBox(height: 8),
          Row(
            children: ActivityType.values.map((type) {
              final isSelected = _type == type;
              final color = type == ActivityType.booster ? AppColors.pastelGreen : AppColors.pastelPink;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _type = type),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected ? color : itemBg,
                      border: Border.all(color: borderColor, width: 1),
                    ),
                    child: Center(
                      child: Text(
                        type == ActivityType.booster ? 'activity.booster'.tr() : 'activity.drainer'.tr(),
                        style: TextStyle(color: textColor, fontWeight: FontWeight.w700, fontSize: 12, letterSpacing: 0.5),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),

          Text('ВЕС', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1, color: textColor)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(5, (index) {
              final value = index + 1;
              final isSelected = _weight == value;
              return GestureDetector(
                onTap: () => setState(() => _weight = value),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isSelected ? themeColor : itemBg,
                    shape: BoxShape.circle,
                    border: Border.all(color: borderColor, width: 1),
                  ),
                  child: Center(
                    child: Text('$value', style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: themeColor,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                side: BorderSide(color: borderColor, width: 1),
              ),
              child: const Text('СОХРАНИТЬ', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 1)),
            ),
          ),
        ],
      ),
    );
  }
}
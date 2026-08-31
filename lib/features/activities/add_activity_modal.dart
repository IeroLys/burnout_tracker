import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import '../../core/providers/repositories_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/activity_type.dart';
import '../../data/models/preset_activity.dart';

class AddActivityModal extends StatefulWidget {
  final PresetActivity? preset;
  const AddActivityModal({super.key, this.preset});

  @override
  State<AddActivityModal> createState() => _AddActivityModalState();
}

class _AddActivityModalState extends State<AddActivityModal> {
  late TextEditingController _nameController;
  late TextEditingController _emojiController;
  late ActivityType _type;
  int _weight = 3;
  bool _saveAsPreset = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.preset?.name ?? '');
    _emojiController = TextEditingController(text: widget.preset?.emoji ?? '');
    _type = widget.preset?.type ?? ActivityType.booster;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emojiController.dispose();
    super.dispose();
  }

  void _save() {
    if (_nameController.text.trim().isEmpty) return;
    final repos = context.read<RepositoriesProvider>();
    final name = _nameController.text.trim();
    final emoji = _emojiController.text.trim().isEmpty ? null : _emojiController.text.trim();

    repos.activityRepo.create(name: name, type: _type, weight: _weight, presetId: widget.preset?.id);
    if (_saveAsPreset) {
      repos.presetRepo.create(name: name, type: _type, emoji: emoji);
    }

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('activity.added'.tr()), duration: const Duration(seconds: 1), backgroundColor: Colors.black87),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? Colors.white24 : Colors.black;
    final itemBg = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;
    final themeColor = _type == ActivityType.booster ? AppColors.pastelGreen : AppColors.pastelPink;
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom + MediaQuery.of(context).padding.bottom + 16.0;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomPadding, left: 20, right: 20, top: 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.preset != null ? _nameController.text.toUpperCase() : 'activity.title'.tr().toUpperCase(),
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 1, color: textColor),
                ),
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

            if (widget.preset == null) ...[
              Text('activity.name'.tr().toUpperCase(), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1, color: textColor)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _nameController,
                      autofocus: true,
                      style: TextStyle(color: textColor),
                      decoration: InputDecoration(
                        hintText: 'activity.name_hint'.tr(),
                        hintStyle: TextStyle(color: textColor.withOpacity(0.5)),
                        filled: true,
                        fillColor: itemBg,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                        border: OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: borderColor, width: 1)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: borderColor, width: 1)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: borderColor, width: 2)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 56,
                    child: TextField(
                      controller: _emojiController,
                      maxLength: 2,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 20),
                      decoration: InputDecoration(
                        hintText: '😊',
                        counterText: '',
                        filled: true,
                        fillColor: itemBg,
                        contentPadding: const EdgeInsets.symmetric(vertical: 14),
                        border: OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: borderColor, width: 1)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: borderColor, width: 1)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: borderColor, width: 2)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              Text('activity.type'.tr().toUpperCase(), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1, color: textColor)),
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
              const SizedBox(height: 16),
              
              Row(
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: Checkbox(
                      value: _saveAsPreset,
                      onChanged: (value) => setState(() => _saveAsPreset = value ?? false),
                      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                      side: BorderSide(color: borderColor, width: 1),
                      activeColor: themeColor,
                      checkColor: Colors.black,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text('activity.save_as_preset'.tr(), style: TextStyle(color: textColor, fontSize: 14)),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],

            Text('activity.weight'.tr().toUpperCase(), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1, color: textColor)),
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
                onPressed: _nameController.text.trim().isEmpty ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: themeColor,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                  side: BorderSide(color: borderColor, width: 1),
                  disabledBackgroundColor: itemBg,
                  disabledForegroundColor: textColor.withOpacity(0.5),
                ),
                child: Text('activity.add_to_today'.tr().toUpperCase(), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 1)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
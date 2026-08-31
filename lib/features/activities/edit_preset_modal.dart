import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/providers/repositories_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/activity_type.dart';
import '../../data/models/preset_activity.dart';

class EditPresetModal extends StatefulWidget {
  final PresetActivity preset;

  const EditPresetModal({super.key, required this.preset});

  @override
  State<EditPresetModal> createState() => _EditPresetModalState();
}

class _EditPresetModalState extends State<EditPresetModal> {
  late TextEditingController _nameController;
  late TextEditingController _emojiController;
  late ActivityType _type;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.preset.name);
    _emojiController = TextEditingController(text: widget.preset.emoji ?? '');
    _type = widget.preset.type;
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
    final updatedPreset = PresetActivity(
      id: widget.preset.id,
      name: _nameController.text.trim(),
      isDefault: widget.preset.isDefault,
      typeIndex: _type.index,
      emoji: _emojiController.text.trim().isEmpty ? null : _emojiController.text.trim(),
    );

    repos.presetRepo.update(updatedPreset);
    Navigator.pop(context);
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
                Text('РЕДАКТИРОВАНИЕ', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 1, color: textColor)),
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

            Text('НАЗВАНИЕ', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1, color: textColor)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _nameController,
                    style: TextStyle(color: textColor),
                    decoration: InputDecoration(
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
                          type == ActivityType.booster ? 'Бустер' : 'Дрейнер',
                          style: TextStyle(color: textColor, fontWeight: FontWeight.w700, fontSize: 12, letterSpacing: 0.5),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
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
                ),
                child: const Text('СОХРАНИТЬ', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 1)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
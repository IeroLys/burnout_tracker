import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import '../../core/providers/repositories_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/checkin_type.dart';

class CheckInModal extends StatefulWidget {
  const CheckInModal({super.key});

  @override
  State<CheckInModal> createState() => _CheckInModalState();
}

class _CheckInModalState extends State<CheckInModal> {
  CheckInType _selectedType = CheckInType.regular;
  int? _selectedEnergy;
  int? _selectedMood;
  int? _selectedSleep;

  final List<Color> _energyColors = [AppColors.energy1, AppColors.energy2, AppColors.energy3, AppColors.energy4, AppColors.energy5];
  final List<Color> _moodColors = [AppColors.energy1, AppColors.energy2, AppColors.energy3, AppColors.energy4, AppColors.energy5];
  final List<Color> _sleepColors = [AppColors.sleep1, AppColors.sleep2, AppColors.sleep3, AppColors.sleep4, AppColors.sleep5];

  void _save() {
    if (_selectedEnergy == null || _selectedMood == null) return;
    if (_selectedType == CheckInType.morning && _selectedSleep == null) return;

    final repos = context.read<RepositoriesProvider>();
    repos.checkInRepo.create(
      type: _selectedType,
      energy: _selectedEnergy!,
      mood: _selectedMood!,
      sleep: _selectedType == CheckInType.morning ? _selectedSleep : null,
    );
    Navigator.pop(context);
  }

  Widget _buildSelector(List<Color> colors, int? selected, ValueChanged<int?> onChanged, Color borderColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(5, (index) {
        final value = index + 1;
        final isSelected = selected == value;
        return GestureDetector(
          onTap: () => onChanged(value),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isSelected ? colors[index] : Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(color: borderColor, width: 1), // Всегда чёрная/белая рамка
            ),
            child: Center(
              child: Text(
                '$value',
                style: TextStyle(
                  color: isSelected ? Colors.black : (borderColor == Colors.black ? Colors.black54 : Colors.white70),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? Colors.white24 : Colors.black;
    final textColor = isDark ? Colors.white : Colors.black;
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
                Text('checkin.title'.tr().toUpperCase(), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 1, color: textColor)),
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

            Text('checkin.type'.tr().toUpperCase(), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1, color: textColor)),
            const SizedBox(height: 8),
            Row(
              children: CheckInType.values.map((type) {
                final isSelected = _selectedType == type;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedType = type),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.pastelBlue : Colors.transparent,
                        border: Border.all(color: borderColor, width: 1),
                      ),
                      child: Center(
                        child: Text(
                          type == CheckInType.morning ? 'checkin.type_morning'.tr() : type == CheckInType.regular ? 'checkin.type_regular'.tr() : 'checkin.type_evening'.tr(),
                          style: TextStyle(color: textColor, fontWeight: FontWeight.w700, fontSize: 12, letterSpacing: 0.5),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            Text('checkin.energy'.tr().toUpperCase(), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1, color: textColor)),
            const SizedBox(height: 8),
            _buildSelector(_energyColors, _selectedEnergy, (v) => setState(() => _selectedEnergy = v), borderColor),
            const SizedBox(height: 20),

            Text('checkin.mood'.tr().toUpperCase(), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1, color: textColor)),
            const SizedBox(height: 8),
            _buildSelector(_moodColors, _selectedMood, (v) => setState(() => _selectedMood = v), borderColor),
            const SizedBox(height: 20),

            if (_selectedType == CheckInType.morning) ...[
              Text('checkin.sleep'.tr().toUpperCase(), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1, color: textColor)),
              const SizedBox(height: 8),
              _buildSelector(_sleepColors, _selectedSleep, (v) => setState(() => _selectedSleep = v), borderColor),
              const SizedBox(height: 20),
            ],

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: (_selectedEnergy != null && _selectedMood != null && (_selectedType != CheckInType.morning || _selectedSleep != null)) ? _save : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.pastelGreen,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                  side: BorderSide(color: borderColor, width: 1),
                  disabledBackgroundColor: Colors.grey.shade300,
                  disabledForegroundColor: Colors.black54,
                ),
                child: Text('checkin.save'.tr().toUpperCase(), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 1)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
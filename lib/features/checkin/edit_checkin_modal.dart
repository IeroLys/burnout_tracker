import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/providers/repositories_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/check_in.dart';
import '../../data/models/checkin_type.dart';

class EditCheckInModal extends StatefulWidget {
  final CheckIn checkIn;

  const EditCheckInModal({super.key, required this.checkIn});

  @override
  State<EditCheckInModal> createState() => _EditCheckInModalState();
}

class _EditCheckInModalState extends State<EditCheckInModal> {
  late CheckInType _selectedType;
  late int _selectedEnergy;
  late int _selectedMood;
  int? _selectedSleep;

  final List<Color> _energyColors = [AppColors.energy1, AppColors.energy2, AppColors.energy3, AppColors.energy4, AppColors.energy5];
  final List<Color> _moodColors = [AppColors.energy1, AppColors.energy2, AppColors.energy3, AppColors.energy4, AppColors.energy5];
  final List<Color> _sleepColors = [AppColors.sleep1, AppColors.sleep2, AppColors.sleep3, AppColors.sleep4, AppColors.sleep5];

  @override
  void initState() {
    super.initState();
    _selectedType = widget.checkIn.type;
    _selectedEnergy = widget.checkIn.energy;
    _selectedMood = widget.checkIn.mood;
    _selectedSleep = widget.checkIn.sleep;
  }

  void _save() {
    final repos = context.read<RepositoriesProvider>();
    final updatedCheckIn = CheckIn(
      id: widget.checkIn.id,
      timestamp: widget.checkIn.timestamp,
      typeIndex: _selectedType.index,
      energy: _selectedEnergy,
      mood: _selectedMood,
      sleep: _selectedType == CheckInType.morning ? _selectedSleep : null,
    );

    repos.checkInRepo.update(updatedCheckIn);
    Navigator.pop(context);
  }

  Widget _buildSelector(List<Color> colors, int selected, ValueChanged<int> onChanged, Color borderColor) {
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
              border: Border.all(color: borderColor, width: 1),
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
    final bottomPadding = MediaQuery.of(context).padding.bottom + 16.0;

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
                Text('РЕДАКТИРОВАНИЕ CHECK-IN', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 1, color: textColor)),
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
                          type == CheckInType.morning ? 'Утро' : type == CheckInType.regular ? 'Обычный' : 'Вечер',
                          style: TextStyle(color: textColor, fontWeight: FontWeight.w700, fontSize: 12, letterSpacing: 0.5),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            Text('ЭНЕРГИЯ', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1, color: textColor)),
            const SizedBox(height: 8),
            _buildSelector(_energyColors, _selectedEnergy, (v) => setState(() => _selectedEnergy = v), borderColor),
            const SizedBox(height: 20),

            Text('НАСТРОЕНИЕ', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1, color: textColor)),
            const SizedBox(height: 8),
            _buildSelector(_moodColors, _selectedMood, (v) => setState(() => _selectedMood = v), borderColor),
            const SizedBox(height: 20),

            if (_selectedType == CheckInType.morning) ...[
              Text('СОН', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1, color: textColor)),
              const SizedBox(height: 8),
              _buildSelector(_sleepColors, _selectedSleep ?? 3, (v) => setState(() => _selectedSleep = v), borderColor),
              const SizedBox(height: 20),
            ],

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.pastelGreen,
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
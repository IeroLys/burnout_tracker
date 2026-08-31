import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import '../../core/providers/repositories_provider.dart';
import '../../core/services/notification_service.dart';
import '../../core/theme/app_colors.dart';

class AddNotificationModal extends StatefulWidget {
  const AddNotificationModal({super.key});

  @override
  State<AddNotificationModal> createState() => _AddNotificationModalState();
}

class _AddNotificationModalState extends State<AddNotificationModal> {
  TimeOfDay _selectedTime = const TimeOfDay(hour: 9, minute: 0);
  String _message = '';
  bool _useCustom = false;

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: Colors.black),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedTime) {
      setState(() => _selectedTime = picked);
    }
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

      void _save() async {
    if (_message.trim().isEmpty) return;

    // 1. Проверяем разрешение (это await)
    final hasPermission = await NotificationService().canScheduleExactAlarms();
    
    // 2. ГАРАНТИЯ БЕЗОПАСНОСТИ: если виджет закрыли во время await, выходим
    if (!mounted) return;
    
    if (!hasPermission) {
      showDialog(
        // Используем context здесь безопасно, т.к. выше есть проверка mounted
        context: context,
        builder: (dialogContext) { // ← Используем dialogContext внутри билдера
          final isDark = Theme.of(dialogContext).brightness == Brightness.dark;
          return AlertDialog(
            backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            title: Text('Требуется разрешение', style: TextStyle(color: isDark ? Colors.white : Colors.black)),
            content: Text(
              'Для работы уведомлений нужно разрешить точные будильники в настройках системы.',
              style: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Отмена'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  NotificationService().openExactAlarmSettings();
                },
                child: const Text('Открыть настройки'),
              ),
            ],
          );
        },
      );
      return; // Завершаем выполнение, так как разрешения нет
    }

    // 3. Получаем repos ДО следующего await
    final repos = context.read<RepositoriesProvider>();
    
    // 4. Создаем уведомление (это await)
    final notification = await repos.notificationRepo.create(
      time: _formatTime(_selectedTime),
      message: _message.trim(),
      enabled: true,
    );

    // 5. ГАРАНТИЯ БЕЗОПАСНОСТИ
    if (!mounted) return;

    // 6. Планируем (это await)
    await NotificationService().scheduleNotification(notification);

    // 7. ФИНАЛЬНАЯ ГАРАНТИЯ БЕЗОПАСНОСТИ перед закрытием
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? Colors.white24 : Colors.black;
    final itemBg = isDark ? const Color(0xFF1E1E1E) : Colors.white;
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
                Text('settings.notification_title'.tr().toUpperCase(), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 1, color: textColor)),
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

            Text('settings.time'.tr().toUpperCase(), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1, color: textColor)),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _selectTime,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                decoration: BoxDecoration(
                  color: itemBg,
                  border: Border.all(color: borderColor, width: 1),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_formatTime(_selectedTime), style: TextStyle(fontSize: 16, color: textColor, fontWeight: FontWeight.w600)),
                    const Icon(Icons.access_time, size: 20, color: Colors.black),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            Text('settings.presets'.tr().toUpperCase(), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1, color: textColor)),
            const SizedBox(height: 8),
            ...['settings.preset_1', 'settings.preset_2', 'settings.preset_3', 'settings.preset_4'].map((key) {
              final text = key.tr();
              final isSelected = _message == text && !_useCustom;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _message = text;
                    _useCustom = false;
                  });
                },
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.pastelGreen : itemBg,
                    border: Border.all(color: borderColor, width: 1),
                  ),
                  child: Text(text, style: TextStyle(color: textColor, fontSize: 14, fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500)),
                ),
              );
            }).toList(),
            const SizedBox(height: 16),

            Row(
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: Checkbox(
                    value: _useCustom,
                    onChanged: (v) => setState(() {
                      _useCustom = v ?? false;
                      if (!_useCustom) _message = '';
                    }),
                    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                    side: BorderSide(color: borderColor, width: 1),
                    activeColor: AppColors.pastelGreen,
                    checkColor: Colors.black,
                  ),
                ),
                const SizedBox(width: 8),
                Text('settings.custom'.tr(), style: TextStyle(color: textColor, fontSize: 14)),
              ],
            ),
            if (_useCustom) ...[
              const SizedBox(height: 8),
              TextField(
                maxLines: 2,
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  hintText: 'settings.message'.tr(),
                  hintStyle: TextStyle(color: textColor.withOpacity(0.5)),
                  filled: true,
                  fillColor: itemBg,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  border: OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: borderColor, width: 1)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: borderColor, width: 1)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: borderColor, width: 2)),
                ),
                onChanged: (v) => setState(() => _message = v),
              ),
            ],
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _message.trim().isEmpty ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.pastelGreen,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                  side: BorderSide(color: borderColor, width: 1),
                  disabledBackgroundColor: Colors.grey.shade300,
                  disabledForegroundColor: Colors.black54,
                ),
                child: Text('settings.save'.tr().toUpperCase(), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 1)),
              ),
            ),
          ],
        ),
      ),
    );
    }
}
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import '../../core/providers/repositories_provider.dart';
import '../../core/services/notification_service.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/app_notification.dart';

class EditNotificationModal extends StatefulWidget {
  final AppNotification notification;

  const EditNotificationModal({super.key, required this.notification});

  @override
  State<EditNotificationModal> createState() => _EditNotificationModalState();
}

class _EditNotificationModalState extends State<EditNotificationModal> {
  late TimeOfDay _selectedTime;
  late String _message;
  late bool _useCustom;

  @override
  void initState() {
    super.initState();
    final parts = widget.notification.time.split(':');
    _selectedTime = TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
    _message = widget.notification.message;
    
    // Проверяем, является ли сообщение пресетом
    final presets = [
      'settings.preset_1'.tr(),
      'settings.preset_2'.tr(),
      'settings.preset_3'.tr(),
      'settings.preset_4'.tr(),
    ];
    _useCustom = !presets.contains(_message);
  }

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

    final repos = context.read<RepositoriesProvider>();
    
    // Сначала отменяем старое уведомление
    await NotificationService().cancelNotification(widget.notification.id);

    // Создаём обновлённое уведомление (с тем же ID, чтобы заменить его)
    final updatedNotification = AppNotification(
      id: widget.notification.id,
      time: _formatTime(_selectedTime),
      message: _message.trim(),
      enabled: widget.notification.enabled,
    );

    // Сохраняем в Hive (put перезапишет старый по ID)
    await repos.notificationRepo.update(updatedNotification);
    
    // Если оно включено, планируем заново
    if (updatedNotification.enabled) {
      await NotificationService().scheduleNotification(updatedNotification);
    }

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

            Text('ВРЕМЯ', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1, color: textColor)),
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

            Text('ТЕКСТ', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1, color: textColor)),
            const SizedBox(height: 8),
            
            // Пресеты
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
                Text('Свой текст', style: TextStyle(color: textColor, fontSize: 14)),
              ],
            ),
            if (_useCustom) ...[
              const SizedBox(height: 8),
              TextField(
                maxLines: 2,
                controller: TextEditingController(text: _message),
                onChanged: (v) => setState(() => _message = v),
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  hintText: 'Введите текст',
                  hintStyle: TextStyle(color: textColor.withOpacity(0.5)),
                  filled: true,
                  fillColor: itemBg,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  border: OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: borderColor, width: 1)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: borderColor, width: 1)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: borderColor, width: 2)),
                ),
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
                child: const Text('СОХРАНИТЬ', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 1)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
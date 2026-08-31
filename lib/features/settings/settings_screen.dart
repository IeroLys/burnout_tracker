import 'package:burnout_tracker/features/settings/edit_notification_modal.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import '../../core/theme/theme_provider.dart';
import '../../core/providers/repositories_provider.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/backup_service.dart';
import 'add_notification_modal.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final repos = context.watch<RepositoriesProvider>();
    final notifications = repos.notificationRepo.getAll();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final borderColor = isDark ? Colors.white24 : Colors.black;
    final sectionBg = isDark ? const Color(0xFF2C2C2C) : const Color(0xFFF5F5DC);
    final itemBg = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;
    final subTextColor = isDark ? Colors.white70 : const Color(0xFF666666);
    final toggleOnBg = isDark ? const Color(0xFF4CAF50) : const Color(0xFFC8E6C9);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // === Theme Section ===
              _buildSection(
                title: 'settings.theme'.tr(),
                borderColor: borderColor,
                sectionBg: sectionBg,
                textColor: textColor,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      themeProvider.themeMode == ThemeMode.dark 
                          ? 'settings.dark'.tr() 
                          : 'settings.light'.tr(),
                      style: TextStyle(color: textColor, fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                    _buildCustomToggle(
                      value: themeProvider.themeMode == ThemeMode.dark,
                      onChanged: (v) => themeProvider.toggleTheme(v),
                      toggleOnBg: toggleOnBg,
                      borderColor: borderColor,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // === Notifications Section ===
              _buildSection(
                title: 'settings.notifications'.tr(),
                borderColor: borderColor,
                sectionBg: sectionBg,
                textColor: textColor,
                child: Column(
                  children: [
                    ...notifications.map((n) => _buildNotificationItem(
                     context,
                      n, 
                      repos, 
                      borderColor, 
                      itemBg, 
                      textColor, 
                      subTextColor, 
                      toggleOnBg,
                    // ignore: unnecessary_to_list_in_spreads
                    )).toList(),
                    const SizedBox(height: 10),
                    _buildActionButton(
                      text: 'settings.add_notification'.tr(),
                      borderColor: borderColor,
                      itemBg: itemBg,
                      textColor: textColor,
                      onPressed: () => _openAddNotification(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

                            // === Test Notifications ===
              _buildSection(
                title: 'ТЕСТ УВЕДОМЛЕНИЙ',
                borderColor: borderColor,
                sectionBg: sectionBg,
                textColor: textColor,
                child: Column(
                  children: [
                    _buildActionButton(
                      text: 'Тест уведомления',
                      borderColor: borderColor,
                      itemBg: itemBg,
                      textColor: textColor,
                      onPressed: () => _sendTestNotification(context),
                      icon: Icons.notifications_active,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // === Language Section ===
              _buildSection(
                title: 'settings.language'.tr(),
                borderColor: borderColor,
                sectionBg: sectionBg,
                textColor: textColor,
                child: Row(
                  children: [
                    Expanded(
                      child: _buildLanguageButton(
                        context: context, // ✅ ДОБАВЛЕНО
                        label: 'Русский',
                        locale: const Locale('ru'),
                        isSelected: context.locale == const Locale('ru'),
                        borderColor: borderColor,
                        itemBg: itemBg,
                        textColor: textColor,
                        toggleOnBg: toggleOnBg,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildLanguageButton(
                        context: context, // ✅ ДОБАВЛЕНО
                        label: 'English',
                        locale: const Locale('en'),
                        isSelected: context.locale == const Locale('en'),
                        borderColor: borderColor,
                        itemBg: itemBg,
                        textColor: textColor,
                        toggleOnBg: toggleOnBg,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // === Backup / Import Section ===
              _buildSection(
                title: 'settings.backup'.tr(),
                borderColor: borderColor,
                sectionBg: sectionBg,
                textColor: textColor,
                child: Column(
                  children: [
                    _buildActionButton(
                      text: 'settings.export'.tr(),
                      borderColor: borderColor,
                      itemBg: itemBg,
                      textColor: textColor,
                      onPressed: () => _exportData(context, repos),
                      icon: Icons.upload,
                    ),
                    const SizedBox(height: 10),
                    _buildActionButton(
                      text: 'settings.import'.tr(),
                      borderColor: borderColor,
                      itemBg: itemBg,
                      textColor: textColor,
                      onPressed: () => _importData(context, repos),
                      icon: Icons.download,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20), // Отступ снизу для скролла
            ],
          ),
        ),
      ),
    );
  }

  // === Универсальная секция ===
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

  // === Кастомный переключатель (как в CSS) ===
  Widget _buildCustomToggle({
    required bool value,
    required ValueChanged<bool> onChanged,
    required Color toggleOnBg,
    required Color borderColor,
  }) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: Container(
        width: 50,
        height: 25,
        decoration: BoxDecoration(
          color: value ? toggleOnBg : Colors.grey.shade300,
          border: Border.all(color: borderColor, width: 1),
          borderRadius: BorderRadius.circular(12.5),
        ),
        child: Stack(
          children: [
            AnimatedAlign(
              duration: const Duration(milliseconds: 200),
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: 21,
                height: 21,
                margin: const EdgeInsets.all(1),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: borderColor, width: 1),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

    Widget _buildNotificationItem(
    BuildContext context,
    dynamic notification,
    RepositoriesProvider repos,
    Color borderColor,
    Color itemBg,
    Color textColor,
    Color subTextColor,
    Color toggleOnBg,
  ) {
    return GestureDetector(
      onTap: () => _openEditNotification(context, notification), // ✅ Тап для редактирования
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(15),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: itemBg,
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(notification.time, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: textColor)),
            const SizedBox(height: 5),
            Text(notification.message, style: TextStyle(fontSize: 14, color: subTextColor)),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    _buildCustomToggle(
                      value: notification.enabled,
                      onChanged: (v) async {
                        await repos.notificationRepo.toggle(notification.id);
                        if (notification.enabled) {
                          await NotificationService().cancelNotification(notification.id);
                        } else {
                          await NotificationService().scheduleNotification(notification);
                        }
                      },
                      toggleOnBg: toggleOnBg,
                      borderColor: borderColor,
                    ),
                    const SizedBox(width: 10),
                    Text(notification.enabled ? 'settings.enabled'.tr() : 'settings.disabled'.tr(), 
                      style: TextStyle(fontSize: 14, color: textColor)),
                  ],
                ),
                // Останавливаем всплытие события, чтобы тап по крестику не открывал редактирование
                GestureDetector(
                  onTap: () async {
                    await NotificationService().cancelNotification(notification.id);
                    await repos.notificationRepo.delete(notification.id);
                  },
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      border: Border.all(color: borderColor, width: 1),
                      color: itemBg,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close, size: 18, color: Colors.red),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ✅ Модалка редактирования уведомления
  void _openEditNotification(BuildContext context, dynamic notification) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF121212) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.zero),
        side: BorderSide(color: Colors.black, width: 1),
      ),
      builder: (context) => EditNotificationModal(notification: notification),
    );
  }

  // === Кнопка действия (для уведомлений, экспорта, импорта) ===
  Widget _buildActionButton({
    required String text,
    required Color borderColor,
    required Color itemBg,
    required Color textColor,
    required VoidCallback onPressed,
    IconData? icon,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: itemBg,
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: textColor),
              const SizedBox(width: 8),
            ],
            Text(
              text,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: textColor),
            ),
          ],
        ),
      ),
    );
  }

  // === Кнопка выбора языка ===
    Widget _buildLanguageButton({
    required BuildContext context, // ✅ ДОБАВЛЕНО
    required String label,
    required Locale locale,
    required bool isSelected,
    required Color borderColor,
    required Color itemBg,
    required Color textColor,
    required Color toggleOnBg,
  }) {
    return GestureDetector(
      onTap: () => context.setLocale(locale), // Теперь context известен
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: isSelected ? toggleOnBg : itemBg,
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }

  void _openAddNotification(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.zero), // Строгий верхний край
        side: BorderSide(color: Colors.black, width: 1), // Чёрная рамка сверху
      ),
      builder: (context) => const AddNotificationModal(),
    );
  }

  Future<void> _exportData(BuildContext context, RepositoriesProvider repos) async {
    await BackupService.exportData(repos);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('settings.export_success'.tr())),
      );
    }
  }

  Future<void> _importData(BuildContext context, RepositoriesProvider repos) async {
    final success = await BackupService.importData(repos);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? 'settings.import_success'.tr() : 'settings.import_error'.tr()),
        ),
      );
    }
  }

    Future<void> _sendTestNotification(BuildContext context) async {
    final hasPermission = await NotificationService().canScheduleExactAlarms();
    
    if (!hasPermission) {
      if (context.mounted) {
        showDialog(
          context: context,
          builder: (context) {
            final isDark = Theme.of(context).brightness == Brightness.dark;
            return AlertDialog(
              backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
              title: Text('Требуется разрешение', style: TextStyle(color: isDark ? Colors.white : Colors.black)),
              content: Text(
                'Для работы уведомлений нужно разрешить точные будильники в настройках системы.',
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
                    NotificationService().openExactAlarmSettings();
                  },
                  child: const Text('Открыть настройки'),
                ),
              ],
            );
          },
        );
      }
      return;
    }

    await NotificationService().sendTestNotification();
    
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Тестовое уведомление отправлено! Проверьте через 5 секунд.'),
          backgroundColor: Colors.black87,
        ),
      );
    }
  }

}
import 'package:burnout_tracker/core/providers/navigation_provider.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'app.dart';
import 'core/theme/theme_provider.dart';
import 'core/providers/repositories_provider.dart';
import 'core/services/notification_service.dart';

import 'data/models/check_in.dart';
import 'data/models/activity_instance.dart';
import 'data/models/preset_activity.dart';
import 'data/models/app_notification.dart';
import 'package:timezone/data/latest.dart' as tz;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  tz.initializeTimeZones();
  await Hive.initFlutter();

  Hive.registerAdapter(CheckInAdapter());
  Hive.registerAdapter(ActivityInstanceAdapter());
  Hive.registerAdapter(PresetActivityAdapter());
  Hive.registerAdapter(AppNotificationAdapter());

  final repositories = RepositoriesProvider();
  await repositories.init();

  // Инициализация сервиса уведомлений
  await NotificationService().init();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('ru'), Locale('en')],
      path: 'assets/translations',
      fallbackLocale: const Locale('ru'),
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider.value(value: repositories),
          ChangeNotifierProvider(create: (_) => NavigationProvider()),
        ],
        child: const App(),
      ),
    ),
  );
}
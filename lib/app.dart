import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'core/providers/navigation_provider.dart';
import 'features/home/home_screen.dart';
import 'features/activities/activities_screen.dart';
import 'features/statistics/statistics_screen.dart';
import 'features/settings/settings_screen.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return MaterialApp(
      title: 'InBalance',
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,
      home: const MainScaffold(),
    );
  }
}


 class MainScaffold extends StatelessWidget {
  const MainScaffold({super.key});

  @override
  Widget build(BuildContext context) {
    final navProvider = context.watch<NavigationProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final borderColor = isDark ? Colors.white24 : Colors.black;
    final activeBgColor = isDark ? const Color(0xFF2C2C2C) : const Color(0xFFF5F5DC);
    final textColor = isDark ? Colors.white : Colors.black;

    const List<Widget> screens = [
      HomeScreen(),
      ActivitiesScreen(),
      StatisticsScreen(),
      SettingsScreen(),
    ];

    return Scaffold(
      backgroundColor: bgColor,
      body: screens[navProvider.currentIndex],
      bottomNavigationBar: SafeArea(
        top: false,
        bottom: true,
        child: Container(
          height: 65, // ✅ Фиксированная высота навигации
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: borderColor, width: 1)),
            color: bgColor,
          ),
          child: Row(
            children: [
              _buildNavItem(context, 0, 'nav.home'.tr(), navProvider.currentIndex, activeBgColor, borderColor, textColor),
              _buildNavItem(context, 1, 'nav.activities'.tr(), navProvider.currentIndex, activeBgColor, borderColor, textColor),
              _buildNavItem(context, 2, 'nav.statistics'.tr(), navProvider.currentIndex, activeBgColor, borderColor, textColor),
              _buildNavItem(context, 3, 'nav.settings'.tr(), navProvider.currentIndex, activeBgColor, borderColor, textColor),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context,
    int index,
    String label,
    int currentIndex,
    Color activeBgColor,
    Color borderColor,
    Color textColor,
  ) {
    final isActive = currentIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => context.read<NavigationProvider>().setIndex(index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
          decoration: BoxDecoration(
            color: isActive ? activeBgColor : Colors.transparent,
            border: Border(
              right: BorderSide(color: borderColor, width: 1),
            ),
          ),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                  color: textColor,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
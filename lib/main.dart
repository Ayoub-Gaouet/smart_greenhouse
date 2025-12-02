import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_greenhouse/services/bluetooth_service.dart';
import 'package:smart_greenhouse/services/database_service.dart';
import 'package:smart_greenhouse/utils/theme.dart';
import 'package:smart_greenhouse/viewmodels/home_viewmodel.dart';
import 'package:smart_greenhouse/views/alerts_screen.dart';
import 'package:smart_greenhouse/views/control_screen.dart';
import 'package:smart_greenhouse/views/home_screen.dart';
import 'package:smart_greenhouse/views/monitoring_screen.dart';
import 'package:smart_greenhouse/views/settings_screen.dart';
import 'package:smart_greenhouse/utils/translations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Services
  final dbService = DatabaseService();
  await dbService.init();
  Get.put(dbService);

  Get.put(BluetoothService());
  Get.put(HomeViewModel());

  // Load saved locale
  final prefs = await SharedPreferences.getInstance();
  final savedLanguage = prefs.getString('language_code') ?? 'en';
  final savedCountry = prefs.getString('language_country') ?? 'US';

  runApp(MyApp(locale: Locale(savedLanguage, savedCountry)));
}

class MyApp extends StatelessWidget {
  final Locale locale;

  const MyApp({super.key, required this.locale});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Smart Greenhouse',
      translations: AppTranslations(),
      locale: locale,
      fallbackLocale: const Locale('en', 'US'),
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const MainLayout(),
    );
  }
}

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    ControlScreen(),
    const MonitoringScreen(),
    const AlertsScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.dashboard),
            label: 'home'.tr,
          ),
          NavigationDestination(
            icon: const Icon(Icons.tune),
            label: 'control'.tr,
          ),
          NavigationDestination(
            icon: const Icon(Icons.show_chart),
            label: 'monitor'.tr,
          ),
          NavigationDestination(
            icon: const Icon(Icons.notifications),
            label: 'alerts'.tr,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings),
            label: 'settings'.tr,
          ),
        ],
      ),
    );
  }
}

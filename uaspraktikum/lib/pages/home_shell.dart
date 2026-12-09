import 'package:flutter/material.dart';

import '../config/app_info.dart';
import '../services/auth_service.dart';
import '../state/app_state.dart';
import '../ui/app_style.dart';
import 'information_page.dart';
import 'notification_settings_page.dart';
import 'prayer_page.dart';
import 'profile_page.dart';
import 'weather_home_page.dart';

/// Kerangka navigasi utama: Cuaca, Jadwal Salat, Notifikasi, Informasi.
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.appState,
    this.authService,
  });

  final AppState appState;

  /// Opsional untuk injeksi pada pengujian widget.
  final AuthService? authService;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  void _openTab(int index) {
    if (_index == index) return;
    setState(() => _index = index);
  }

  void _openProfile() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProfilePage(authService: widget.authService),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppInfo.appName),
        backgroundColor: appPrimary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          Semantics(
            label: 'Profil',
            child: IconButton(
              key: const Key('home_profile_button'),
              tooltip: 'Profil',
              onPressed: _openProfile,
              icon: const Icon(Icons.account_circle, color: Colors.white),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _index,
        children: [
          WeatherHomePage(
            weatherService: widget.appState.weatherService,
            locationService: widget.appState.locationService,
            onWeatherLoaded: (bundle) {
              widget.appState.updateWeather(bundle);
            },
          ),
          PrayerPage(
            appState: widget.appState,
            onOpenWeatherTab: () => _openTab(0),
          ),
          NotificationSettingsPage(appState: widget.appState),
          const InformationPage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _openTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.wb_sunny_outlined),
            selectedIcon: Icon(Icons.wb_sunny),
            label: 'Cuaca',
          ),
          NavigationDestination(
            icon: Icon(Icons.mosque_outlined),
            selectedIcon: Icon(Icons.mosque),
            label: 'Jadwal Salat',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications_outlined),
            selectedIcon: Icon(Icons.notifications),
            label: 'Notifikasi',
          ),
          NavigationDestination(
            icon: Icon(Icons.info_outline),
            selectedIcon: Icon(Icons.info),
            label: 'Informasi',
          ),
        ],
      ),
    );
  }
}

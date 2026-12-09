import 'package:shared_preferences/shared_preferences.dart';

import '../models/notification_settings.dart';

/// Penyimpanan pengaturan notifikasi.
abstract class SettingsStore {
  Future<NotificationSettings> load();

  Future<void> save(NotificationSettings settings);
}

/// Implementasi produksi memakai SharedPreferences.
class SharedPreferencesSettingsStore implements SettingsStore {
  static const _kEnabled = 'notifications.enabled';
  static const _kRain = 'notifications.rain';
  static const _kClear = 'notifications.clear';
  static const _kHour = 'notifications.hour';
  static const _kMinute = 'notifications.minute';
  // Salat
  static const _kPrayerEnabled = 'notifications.prayerEnabled';
  static const _kPrayerReminderMinutes = 'notifications.prayerReminderMinutes';
  static const _kPrayerFajr = 'notifications.prayerFajr';
  static const _kPrayerDhuhr = 'notifications.prayerDhuhr';
  static const _kPrayerAsr = 'notifications.prayerAsr';
  static const _kPrayerMaghrib = 'notifications.prayerMaghrib';
  static const _kPrayerIsha = 'notifications.prayerIsha';
  static const _kPrayerSound = 'notifications.prayerSound';
  static const _kPrayerVibrate = 'notifications.prayerVibrate';

  @override
  Future<NotificationSettings> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return NotificationSettings(
        enabled: prefs.getBool(_kEnabled) ?? false,
        rainAlerts: prefs.getBool(_kRain) ?? true,
        clearAlerts: prefs.getBool(_kClear) ?? true,
        hour: prefs.getInt(_kHour) ?? 7,
        minute: prefs.getInt(_kMinute) ?? 0,
        prayerEnabled: prefs.getBool(_kPrayerEnabled) ?? false,
        prayerReminderMinutes: prefs.getInt(_kPrayerReminderMinutes) ?? 0,
        prayerFajr: prefs.getBool(_kPrayerFajr) ?? true,
        prayerDhuhr: prefs.getBool(_kPrayerDhuhr) ?? true,
        prayerAsr: prefs.getBool(_kPrayerAsr) ?? true,
        prayerMaghrib: prefs.getBool(_kPrayerMaghrib) ?? true,
        prayerIsha: prefs.getBool(_kPrayerIsha) ?? true,
        prayerSound: prefs.getBool(_kPrayerSound) ?? true,
        prayerVibrate: prefs.getBool(_kPrayerVibrate) ?? true,
      );
    } catch (_) {
      // Penyimpanan tidak tersedia: pakai default agar aplikasi tetap jalan.
      return const NotificationSettings();
    }
  }

  @override
  Future<void> save(NotificationSettings settings) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kEnabled, settings.enabled);
      await prefs.setBool(_kRain, settings.rainAlerts);
      await prefs.setBool(_kClear, settings.clearAlerts);
      await prefs.setInt(_kHour, settings.hour);
      await prefs.setInt(_kMinute, settings.minute);
      await prefs.setBool(_kPrayerEnabled, settings.prayerEnabled);
      await prefs.setInt(_kPrayerReminderMinutes, settings.prayerReminderMinutes);
      await prefs.setBool(_kPrayerFajr, settings.prayerFajr);
      await prefs.setBool(_kPrayerDhuhr, settings.prayerDhuhr);
      await prefs.setBool(_kPrayerAsr, settings.prayerAsr);
      await prefs.setBool(_kPrayerMaghrib, settings.prayerMaghrib);
      await prefs.setBool(_kPrayerIsha, settings.prayerIsha);
      await prefs.setBool(_kPrayerSound, settings.prayerSound);
      await prefs.setBool(_kPrayerVibrate, settings.prayerVibrate);
    } catch (_) {
      // Diabaikan: pengaturan tetap berlaku di sesi berjalan.
    }
  }
}

/// Implementasi untuk pengujian (tanpa plugin platform).
class InMemorySettingsStore implements SettingsStore {
  InMemorySettingsStore([this._settings = const NotificationSettings()]);

  NotificationSettings _settings;

  @override
  Future<NotificationSettings> load() async => _settings;

  @override
  Future<void> save(NotificationSettings settings) async {
    _settings = settings;
  }
}

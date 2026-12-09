import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/forecast.dart';
import '../models/notification_settings.dart';
import '../models/prayer_times.dart';
import 'weather_alert_planner.dart';

/// Kontrak penjadwalan notifikasi (cuaca + salat).
abstract class WeatherNotificationScheduler {
  /// Siapkan plugin + zona waktu. Mengembalikan false jika platform tidak
  /// mendukung notifikasi (mis. unit test / perangkat tanpa fitur ini).
  Future<bool> ensureInitialized();

  /// Minta izin notifikasi (Android 13+ memakai dialog sistem).
  Future<bool> requestPermission();

  /// Jadwalkan ulang notifikasi cuaca dari prakiraan terbaru.
  Future<List<WeatherAlert>> syncWeatherForecast({
    required List<DailyForecast> forecast,
    required NotificationSettings settings,
    required String locationLabel,
  });

  /// Jadwalkan ulang notifikasi salat dari jadwal terbaru.
  Future<List<PrayerAlert>> syncPrayerSchedule({
    required PrayerTimes prayerTimes,
    required NotificationSettings settings,
    required String locationLabel,
    required String timezone,
  });

  Future<void> cancelWeatherAlerts();

  Future<void> cancelPrayerAlerts();

  Future<void> cancelAll();

  Future<void> showTestNotification({required String locationLabel});
}

/// Implementasi tanpa efek (dipakai saat plugin tidak tersedia / pengujian).
class NoopNotificationScheduler implements WeatherNotificationScheduler {
  @override
  Future<bool> ensureInitialized() async => false;

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<List<WeatherAlert>> syncWeatherForecast({
    required List<DailyForecast> forecast,
    required NotificationSettings settings,
    required String locationLabel,
  }) async => const [];

  @override
  Future<List<PrayerAlert>> syncPrayerSchedule({
    required PrayerTimes prayerTimes,
    required NotificationSettings settings,
    required String locationLabel,
    required String timezone,
  }) async => const [];

  @override
  Future<void> cancelWeatherAlerts() async {}

  @override
  Future<void> cancelPrayerAlerts() async {}

  @override
  Future<void> cancelAll() async {}

  @override
  Future<void> showTestNotification({required String locationLabel}) async {}
}

/// Penjadwal notifikasi lokal memakai `flutter_local_notifications`.
class LocalNotificationScheduler implements WeatherNotificationScheduler {
  LocalNotificationScheduler({
    FlutterLocalNotificationsPlugin? plugin,
    DateTime Function()? clock,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
       _clock = clock ?? DateTime.now;

  static const int rainNotificationId = 4101;
  static const int clearNotificationId = 4102;
  static const int prayerNotificationIdBase = 5000;
  static const int prayerReminderNotificationIdBase = 5100;

  static const String weatherChannelId = 'weather_alerts';
  static const String weatherChannelName = 'Peringatan Cuaca';
  static const String weatherChannelDescription =
      'Pengingat lokal berdasarkan prakiraan cuaca (bukan push notification).';

  static const String prayerChannelId = 'prayer_alerts';
  static const String prayerChannelName = 'Jadwal Salat';
  static const String prayerChannelDescription =
      'Pengingat otomatis ketika memasuki waktu salat fardu.';

  final FlutterLocalNotificationsPlugin _plugin;
  final DateTime Function() _clock;

  bool _initialized = false;
  bool _available = true;

  @override
  Future<bool> ensureInitialized() async {
    if (_initialized) return _available;
    _initialized = true;
    try {
      tz.initializeTimeZones();
      await _configureLocalTimezone();

      const androidSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );
      const initializationSettings = InitializationSettings(
        android: androidSettings,
      );
      await _plugin.initialize(settings: initializationSettings);
      return _available = true;
    } catch (_) {
      return _available = false;
    }
  }

  Future<void> _configureLocalTimezone() async {
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      // Tetap pakai lokasi default dari database timezone.
    }
  }

  @override
  Future<bool> requestPermission() async {
    if (!await ensureInitialized()) return false;
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android == null) return false;
      final granted = await android.requestNotificationsPermission();
      return granted ?? false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<List<WeatherAlert>> syncWeatherForecast({
    required List<DailyForecast> forecast,
    required NotificationSettings settings,
    required String locationLabel,
  }) async {
    if (!await ensureInitialized()) return const [];

    final alerts = buildWeatherAlerts(
      forecast: forecast,
      settings: settings,
      locationLabel: locationLabel,
    );

    try {
      await cancelWeatherAlerts();
      for (final alert in alerts) {
        final id = alert.kind == WeatherAlertKind.rain
            ? rainNotificationId
            : clearNotificationId;
        await _scheduleWeather(id: id, alert: alert, settings: settings);
      }
    } catch (_) {}
    return alerts;
  }

  Future<void> _scheduleWeather({
    required int id,
    required WeatherAlert alert,
    required NotificationSettings settings,
  }) async {
    var scheduled = DateTime(
      alert.day.year,
      alert.day.month,
      alert.day.day,
      settings.hour,
      settings.minute,
    );
    final now = _clock();
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    const androidDetails = AndroidNotificationDetails(
      weatherChannelId,
      weatherChannelName,
      channelDescription: weatherChannelDescription,
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      icon: '@mipmap/ic_launcher',
    );
    const details = NotificationDetails(android: androidDetails);

    await _plugin.zonedSchedule(
      id: id,
      title: alert.title,
      body: alert.body,
      scheduledDate: tz.TZDateTime.from(scheduled, tz.local),
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: alert.kind.name,
    );
  }

  @override
  Future<List<PrayerAlert>> syncPrayerSchedule({
    required PrayerTimes prayerTimes,
    required NotificationSettings settings,
    required String locationLabel,
    required String timezone,
  }) async {
    if (!await ensureInitialized()) return const [];

    final alerts = buildPrayerAlerts(
      prayerTimes: prayerTimes,
      settings: settings,
      locationLabel: locationLabel,
      clock: _clock,
    );

    try {
      await cancelPrayerAlerts();
      for (final alert in alerts) {
        final id = alert.reminderMinutes == 0
            ? prayerNotificationIdBase + alert.kind.index
            : prayerReminderNotificationIdBase + alert.kind.index;
        await _schedulePrayer(
          id: id,
          alert: alert,
          settings: settings,
          timezone: timezone,
        );
      }
    } catch (_) {}
    return alerts;
  }

  tz.Location _resolveLocation(String timezone) {
    try {
      if (timezone.isNotEmpty && timezone != 'Waktu lokal') {
        return tz.getLocation(timezone);
      }
    } catch (_) {}
    return tz.local;
  }

  Future<void> _schedulePrayer({
    required int id,
    required PrayerAlert alert,
    required NotificationSettings settings,
    required String timezone,
  }) async {
    final location = _resolveLocation(timezone);

    final androidDetails = AndroidNotificationDetails(
      prayerChannelId,
      prayerChannelName,
      channelDescription: prayerChannelDescription,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      playSound: settings.prayerSound,
      enableVibration: settings.prayerVibrate,
    );
    final details = NotificationDetails(android: androidDetails);

    final scheduledDate = tz.TZDateTime(
      location,
      alert.day.year,
      alert.day.month,
      alert.day.day,
      alert.day.hour,
      alert.day.minute,
    );

    await _plugin.zonedSchedule(
      id: id,
      title: alert.title,
      body: alert.body,
      scheduledDate: scheduledDate,
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: 'prayer_${alert.kind.name}',
    );
  }

  @override
  Future<void> cancelWeatherAlerts() async {
    await _plugin.cancel(id: rainNotificationId);
    await _plugin.cancel(id: clearNotificationId);
  }

  @override
  Future<void> cancelPrayerAlerts() async {
    for (int i = 0; i < 6; i++) {
      await _plugin.cancel(id: prayerNotificationIdBase + i);
      await _plugin.cancel(id: prayerReminderNotificationIdBase + i);
    }
  }

  @override
  Future<void> cancelAll() async {
    if (!await ensureInitialized()) return;
    try {
      await cancelWeatherAlerts();
      await cancelPrayerAlerts();
    } catch (_) {}
  }

  @override
  Future<void> showTestNotification({required String locationLabel}) async {
    if (!await ensureInitialized()) return;
    try {
      const androidDetails = AndroidNotificationDetails(
        weatherChannelId,
        weatherChannelName,
        channelDescription: weatherChannelDescription,
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      );
      await _plugin.show(
        id: 4100,
        title: 'Notifikasi Cuaca Aktif',
        body: 'Pengingat cuaca untuk $locationLabel akan muncul sesuai prakiraan.',
        notificationDetails: const NotificationDetails(android: androidDetails),
      );
    } catch (_) {}
  }
}

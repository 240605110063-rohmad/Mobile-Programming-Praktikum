import '../models/forecast.dart';
import '../models/notification_settings.dart';
import '../models/prayer_times.dart';

enum WeatherAlertKind { rain, clear }

/// Satu notifikasi cuaca yang akan dijadwalkan.
class WeatherAlert {
  const WeatherAlert({
    required this.kind,
    required this.title,
    required this.body,
    required this.day,
  });

  final WeatherAlertKind kind;
  final String title;
  final String body;
  final DateTime day;
}

/// Satu notifikasi salat yang akan dijadwalkan.
class PrayerAlert {
  const PrayerAlert({
    required this.kind,
    required this.title,
    required this.body,
    required this.day,
    this.reminderMinutes = 0,
  });

  final Prayer kind;
  final String title;
  final String body;
  final DateTime day;
  final int reminderMinutes; // 0 = tepat waktu, 5/10/15 = menit sebelumnya
}

const _rainIcons = {'09', '10', '11'};
const _clearIcons = {'01', '02'};

bool _isRainy(DailyForecast forecast) {
  final icon = forecast.icon;
  if (icon.length >= 2 && _rainIcons.contains(icon.substring(0, 2))) {
    return true;
  }
  final description = forecast.description.toLowerCase();
  return description.contains('rain') ||
      description.contains('drizzle') ||
      description.contains('thunder') ||
      description.contains('hujan');
}

bool _isClear(DailyForecast forecast) {
  final icon = forecast.icon;
  if (icon.length >= 2 && _clearIcons.contains(icon.substring(0, 2))) {
    return true;
  }
  final description = forecast.description.toLowerCase();
  return description.contains('clear') ||
      description.contains('sunny') ||
      description.contains('cerah');
}

/// Menyusun rencana notifikasi dari prakiraan cuaca.
List<WeatherAlert> buildWeatherAlerts({
  required List<DailyForecast> forecast,
  required NotificationSettings settings,
  required String locationLabel,
}) {
  if (!settings.enabled || !settings.hasAnyWeatherAlert) return const [];

  final alerts = <WeatherAlert>[];

  if (settings.rainAlerts) {
    final rainy = forecast.where(_isRainy).firstOrNull;
    if (rainy != null) {
      alerts.add(
        WeatherAlert(
          kind: WeatherAlertKind.rain,
          title: 'Peringatan Cuaca Hujan',
          body:
              'Diperkirakan akan turun hujan di $locationLabel pada '
              '${rainy.dayName} (${rainy.description}). Jangan lupa membawa '
              'payung.',
          day: rainy.date,
        ),
      );
    }
  }

  if (settings.clearAlerts) {
    final clear = forecast.where(_isClear).firstOrNull;
    if (clear != null) {
      alerts.add(
        WeatherAlert(
          kind: WeatherAlertKind.clear,
          title: 'Informasi Cuaca Cerah',
          body:
              'Cuaca diperkirakan cerah di $locationLabel pada '
              '${clear.dayName} (${clear.description}). Semoga aktivitas Anda '
              'berjalan lancar.',
          day: clear.date,
        ),
      );
    }
  }

  return alerts;
}

String _prayerMessage(Prayer prayer) {
  switch (prayer) {
    case Prayer.fajr:
      return 'Waktu salat Subuh telah tiba. Mari tunaikan salat tepat waktu.';
    case Prayer.dhuhr:
      return 'Waktu salat Zuhur telah tiba. Jangan lupa menunaikan salat.';
    case Prayer.asr:
      return 'Waktu salat Asar telah tiba. Mari tunaikan salat tepat waktu.';
    case Prayer.maghrib:
      return 'Waktu salat Magrib telah tiba. Semoga ibadah kita selalu terjaga.';
    case Prayer.isha:
      return 'Waktu salat Isya telah tiba. Mari tutup aktivitas hari ini dengan ibadah.';
    case Prayer.sunrise:
      return 'Waktu Syuruq telah tiba.';
  }
}

/// Menyusun rencana notifikasi salat dari jadwal salat aktual.
List<PrayerAlert> buildPrayerAlerts({
  required PrayerTimes prayerTimes,
  required NotificationSettings settings,
  required String locationLabel,
  DateTime Function()? clock,
}) {
  if (!settings.prayerEnabled || !settings.hasAnyPrayerAlert) return const [];

  final now = clock != null ? clock() : DateTime.now();
  final alerts = <PrayerAlert>[];

  for (final prayer in Prayer.values) {
    if (!prayer.isObligatory) continue;

    bool enabledForPrayer = false;
    switch (prayer) {
      case Prayer.fajr:
        enabledForPrayer = settings.prayerFajr;
        break;
      case Prayer.dhuhr:
        enabledForPrayer = settings.prayerDhuhr;
        break;
      case Prayer.asr:
        enabledForPrayer = settings.prayerAsr;
        break;
      case Prayer.maghrib:
        enabledForPrayer = settings.prayerMaghrib;
        break;
      case Prayer.isha:
        enabledForPrayer = settings.prayerIsha;
        break;
      case Prayer.sunrise:
        enabledForPrayer = false;
        break;
    }
    if (!enabledForPrayer) continue;

    final targetTime = prayerTimes.times[prayer];
    if (targetTime == null) continue;

    // 1. Notifikasi tepat waktu salat
    if (targetTime.isAfter(now)) {
      alerts.add(
        PrayerAlert(
          kind: prayer,
          title: 'Sudah Masuk Waktu ${prayer.label}',
          body: _prayerMessage(prayer),
          day: targetTime,
          reminderMinutes: 0,
        ),
      );
    }

    // 2. Notifikasi pengingat sebelum waktu salat (mis. 5, 10, 15 menit sebelumnya)
    final reminderMinutes = settings.prayerReminderMinutes;
    if (reminderMinutes > 0) {
      final reminderTime = targetTime.subtract(Duration(minutes: reminderMinutes));
      if (reminderTime.isAfter(now)) {
        alerts.add(
          PrayerAlert(
            kind: prayer,
            title: 'Pengingat Waktu ${prayer.label}',
            body:
                'Waktu salat ${prayer.label} untuk $locationLabel akan tiba '
                'dalam $reminderMinutes menit.',
            day: reminderTime,
            reminderMinutes: reminderMinutes,
          ),
        );
      }
    }
  }

  return alerts;
}

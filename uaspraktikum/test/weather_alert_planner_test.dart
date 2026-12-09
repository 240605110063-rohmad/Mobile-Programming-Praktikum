import 'package:flutter_test/flutter_test.dart';
import 'package:uaspraktikum/models/forecast.dart';
import 'package:uaspraktikum/models/notification_settings.dart';
import 'package:uaspraktikum/models/prayer_times.dart';
import 'package:uaspraktikum/services/weather_alert_planner.dart';

DailyForecast _forecast({
  required DateTime date,
  required String icon,
  required String description,
}) {
  return DailyForecast(
    date: date,
    icon: icon,
    description: description,
    temperature: 28,
  );
}

void main() {
  final base = DateTime(2026, 11, 13, 12);

  test('menjadwalkan peringatan hujan dari ikon prakiraan', () {
    final alerts = buildWeatherAlerts(
      forecast: [
        _forecast(date: base, icon: '10d', description: 'light rain'),
      ],
      settings: const NotificationSettings(enabled: true),
      locationLabel: 'Malang',
    );

    final rain = alerts.singleWhere(
      (alert) => alert.kind == WeatherAlertKind.rain,
    );
    expect(rain.title, 'Peringatan Cuaca Hujan');
    expect(rain.body, contains('payung'));
    expect(rain.body, contains('Malang'));
  });

  test('menjadwalkan informasi cerah dari deskripsi', () {
    final alerts = buildWeatherAlerts(
      forecast: [
        _forecast(date: base, icon: '01d', description: 'clear sky'),
      ],
      settings: const NotificationSettings(enabled: true),
      locationLabel: 'Malang',
    );

    final clear = alerts.singleWhere(
      (alert) => alert.kind == WeatherAlertKind.clear,
    );
    expect(clear.title, 'Informasi Cuaca Cerah');
  });

  test('tidak ada duplikat: maksimal satu hujan dan satu cerah', () {
    final alerts = buildWeatherAlerts(
      forecast: [
        _forecast(date: base, icon: '10d', description: 'rain'),
        _forecast(
          date: base.add(const Duration(days: 1)),
          icon: '09d',
          description: 'drizzle',
        ),
        _forecast(
          date: base.add(const Duration(days: 2)),
          icon: '01d',
          description: 'clear sky',
        ),
        _forecast(
          date: base.add(const Duration(days: 3)),
          icon: '02d',
          description: 'few clouds',
        ),
      ],
      settings: const NotificationSettings(enabled: true),
      locationLabel: 'Malang',
    );

    expect(alerts.length, 2);
    expect(alerts.where((a) => a.kind == WeatherAlertKind.rain).length, 1);
    expect(alerts.where((a) => a.kind == WeatherAlertKind.clear).length, 1);
  });

  test('menghormati toggle pengguna', () {
    final onlyRain = buildWeatherAlerts(
      forecast: [
        _forecast(date: base, icon: '10d', description: 'rain'),
        _forecast(
          date: base.add(const Duration(days: 1)),
          icon: '01d',
          description: 'clear sky',
        ),
      ],
      settings: const NotificationSettings(
        enabled: true,
        rainAlerts: true,
        clearAlerts: false,
      ),
      locationLabel: 'Malang',
    );

    expect(onlyRain.length, 1);
    expect(onlyRain.single.kind, WeatherAlertKind.rain);
  });

  test('notifikasi nonaktif tidak menghasilkan jadwal', () {
    final alerts = buildWeatherAlerts(
      forecast: [
        _forecast(date: base, icon: '10d', description: 'rain'),
        _forecast(
          date: base.add(const Duration(days: 1)),
          icon: '01d',
          description: 'clear sky',
        ),
      ],
      settings: const NotificationSettings(enabled: false),
      locationLabel: 'Malang',
    );

    expect(alerts, isEmpty);
  });

  test('prakiraan tanpa kondisi cocok tidak menghasilkan jadwal', () {
    final alerts = buildWeatherAlerts(
      forecast: [
        _forecast(date: base, icon: '04d', description: 'broken clouds'),
      ],
      settings: const NotificationSettings(enabled: true),
      locationLabel: 'Malang',
    );

    expect(alerts, isEmpty);
  });

  group('buildPrayerAlerts', () {
    final prayerDay = DateTime(2026, 11, 13);
    DateTime at(int h, int m) => DateTime(prayerDay.year, prayerDay.month, prayerDay.day, h, m);

    final mockPrayerTimes = PrayerTimes(
      locationLabel: 'Kota Malang',
      gregorianDate: prayerDay,
      timezone: 'Asia/Jakarta',
      times: {
        Prayer.fajr: at(4, 30),
        Prayer.sunrise: at(5, 45),
        Prayer.dhuhr: at(11, 30),
        Prayer.asr: at(14, 45),
        Prayer.maghrib: at(17, 40),
        Prayer.isha: at(18, 55),
      },
    );

    test('tidak menjadwalkan jika notifikasi salat nonaktif', () {
      final alerts = buildPrayerAlerts(
        prayerTimes: mockPrayerTimes,
        settings: const NotificationSettings(prayerEnabled: false),
        locationLabel: 'Kota Malang',
        clock: () => at(3, 0),
      );

      expect(alerts, isEmpty);
    });

    test('menjadwalkan 5 waktu salat fardu tepat waktu jika waktu belum lewat', () {
      final alerts = buildPrayerAlerts(
        prayerTimes: mockPrayerTimes,
        settings: const NotificationSettings(
          prayerEnabled: true,
          prayerReminderMinutes: 0,
        ),
        locationLabel: 'Kota Malang',
        clock: () => at(3, 0),
      );

      expect(alerts.length, 5);
      expect(alerts.any((a) => a.kind == Prayer.fajr), isTrue);
      expect(alerts.any((a) => a.kind == Prayer.dhuhr), isTrue);
      expect(alerts.any((a) => a.kind == Prayer.asr), isTrue);
      expect(alerts.any((a) => a.kind == Prayer.maghrib), isTrue);
      expect(alerts.any((a) => a.kind == Prayer.isha), isTrue);
    });

    test('tidak menjadwalkan waktu salat yang sudah lewat', () {
      // Jam 12:00 -> Subuh (04:30) dan Zuhur (11:30) sudah lewat
      final alerts = buildPrayerAlerts(
        prayerTimes: mockPrayerTimes,
        settings: const NotificationSettings(
          prayerEnabled: true,
          prayerReminderMinutes: 0,
        ),
        locationLabel: 'Kota Malang',
        clock: () => at(12, 0),
      );

      expect(alerts.length, 3);
      expect(alerts.any((a) => a.kind == Prayer.fajr), isFalse);
      expect(alerts.any((a) => a.kind == Prayer.dhuhr), isFalse);
      expect(alerts.any((a) => a.kind == Prayer.asr), isTrue);
      expect(alerts.any((a) => a.kind == Prayer.maghrib), isTrue);
      expect(alerts.any((a) => a.kind == Prayer.isha), isTrue);
    });

    test('menghormati toggle per waktu salat (mis. hanya Subuh aktif)', () {
      final alerts = buildPrayerAlerts(
        prayerTimes: mockPrayerTimes,
        settings: const NotificationSettings(
          prayerEnabled: true,
          prayerFajr: true,
          prayerDhuhr: false,
          prayerAsr: false,
          prayerMaghrib: false,
          prayerIsha: false,
        ),
        locationLabel: 'Kota Malang',
        clock: () => at(3, 0),
      );

      expect(alerts.length, 1);
      expect(alerts.first.kind, Prayer.fajr);
    });

    test('menjadwalkan notifikasi masuk waktu + pengingat sebelum salat', () {
      final alerts = buildPrayerAlerts(
        prayerTimes: mockPrayerTimes,
        settings: const NotificationSettings(
          prayerEnabled: true,
          prayerReminderMinutes: 10,
        ),
        locationLabel: 'Kota Malang',
        clock: () => at(3, 0),
      );

      // 5 waktu salat * 2 (tepat waktu + 10 menit sebelum) = 10 notifikasi
      expect(alerts.length, 10);
      final fajrAlerts = alerts.where((a) => a.kind == Prayer.fajr).toList();
      expect(fajrAlerts.length, 2);
      expect(fajrAlerts.any((a) => a.reminderMinutes == 0), isTrue);
      expect(fajrAlerts.any((a) => a.reminderMinutes == 10), isTrue);
    });
  });
}

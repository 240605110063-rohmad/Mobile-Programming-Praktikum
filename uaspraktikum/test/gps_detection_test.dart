import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uaspraktikum/models/device_location.dart';
import 'package:uaspraktikum/pages/weather_home_page.dart';
import 'package:uaspraktikum/services/app_exception.dart';
import 'package:uaspraktikum/services/location_service.dart';
import 'package:uaspraktikum/services/weather_service.dart';

import 'support/test_doubles.dart';

/// LocationService with controllable GPS state for testing.
class _ControllableLocationService extends LocationService {
  _ControllableLocationService({this.gpsEnabled = true, this.error});

  bool gpsEnabled;
  AppException? error;
  int settingsOpenCount = 0;
  int appSettingsOpenCount = 0;

  @override
  Future<bool> isLocationServiceEnabled() async => gpsEnabled;

  @override
  Future<DeviceLocation> currentPosition() async {
    if (!gpsEnabled) {
      throw const LocationFailure(
        LocationFailureReason.serviceDisabled,
        'Aktifkan layanan lokasi pada perangkat agar kami dapat mendeteksi '
        'posisi Anda dan menampilkan informasi cuaca secara otomatis.',
      );
    }
    if (error != null) throw error!;
    return const DeviceLocation(latitude: -7.98, longitude: 112.63);
  }

  @override
  Future<void> openLocationSettings() async {
    settingsOpenCount++;
  }

  @override
  Future<void> openAppSettings() async {
    appSettingsOpenCount++;
  }
}

Widget _buildApp({
  required WeatherService weatherService,
  required LocationService locationService,
}) {
  return MaterialApp(
    home: WeatherHomePage(
      weatherService: weatherService,
      locationService: locationService,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('GPS Detection - Startup', () {
    testWidgets('startup memakai koordinat GPS, bukan kota default', (
      tester,
    ) async {
      final location = _ControllableLocationService();
      final weather = FakeWeatherService();

      await tester.pumpWidget(
        _buildApp(weatherService: weather, locationService: location),
      );
      await tester.pumpAndSettle();

      expect(weather.lastLatitude, -7.98);
      expect(weather.lastLongitude, 112.63);
      expect(weather.lastCity, isNull);
      expect(find.textContaining('Jakarta'), findsNothing);
      expect(find.textContaining('Mountain View'), findsNothing);
    });
  });

  group('GPS Detection - Mati', () {
    testWidgets('GPS mati saat dibuka menampilkan pesan Lokasi Belum Aktif', (
      tester,
    ) async {
      final location = _ControllableLocationService(gpsEnabled: false);
      final weather = FakeWeatherService();

      await tester.pumpWidget(
        _buildApp(weatherService: weather, locationService: location),
      );
      await tester.pumpAndSettle();

      expect(find.text('Lokasi Belum Aktif'), findsOneWidget);
      expect(
        find.textContaining('Aktifkan layanan lokasi pada perangkat'),
        findsOneWidget,
      );
      expect(find.text('Aktifkan Lokasi'), findsOneWidget);
      expect(find.text('Cari Kota Manual'), findsOneWidget);

      // Pastikan error API/network tidak tampil
      expect(find.text('Tidak ada koneksi'), findsNothing);
      expect(find.textContaining('API key'), findsNothing);
      expect(find.textContaining('Jakarta'), findsNothing);
      expect(find.textContaining('Mountain View'), findsNothing);
      expect(weather.calls, 0);
    });

    testWidgets('Tombol Aktifkan Lokasi memanggil openLocationSettings', (
      tester,
    ) async {
      final location = _ControllableLocationService(gpsEnabled: false);

      await tester.pumpWidget(
        _buildApp(
          weatherService: FakeWeatherService(),
          locationService: location,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Aktifkan Lokasi'));
      await tester.pumpAndSettle();

      expect(location.settingsOpenCount, 1);
    });

    testWidgets('Pencarian manual tetap bekerja saat GPS mati', (tester) async {
      final weather = FakeWeatherService();
      final location = _ControllableLocationService(gpsEnabled: false);

      await tester.pumpWidget(
        _buildApp(weatherService: weather, locationService: location),
      );
      await tester.pumpAndSettle();

      // GPS mati pesan tampil
      expect(find.text('Lokasi Belum Aktif'), findsOneWidget);

      // Manual search Jakarta tetap bekerja
      await tester.enterText(find.byType(TextField), 'Jakarta');
      await tester.tap(find.byIcon(Icons.arrow_forward_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Lokasi Belum Aktif'), findsNothing);
      expect(find.text('Malang'), findsOneWidget);
      expect(weather.calls, 1);
    });

    testWidgets('Tombol Cari Kota Manual saat GPS mati fokus ke kolom', (
      tester,
    ) async {
      final location = _ControllableLocationService(gpsEnabled: false);

      await tester.pumpWidget(
        _buildApp(
          weatherService: FakeWeatherService(),
          locationService: location,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(TextButton, 'Cari Kota Manual'));
      await tester.pump();

      expect(find.text('Lokasi Belum Aktif'), findsOneWidget);
      // TextField tetap tersedia
      expect(find.byType(TextField), findsOneWidget);
    });
  });

  group('GPS Detection - Lifecycle', () {
    testWidgets('GPS dimatikan saat background terdeteksi saat resume', (
      tester,
    ) async {
      final location = _ControllableLocationService(gpsEnabled: true);
      final weather = FakeWeatherService();

      await tester.pumpWidget(
        _buildApp(weatherService: weather, locationService: location),
      );
      await tester.pumpAndSettle();

      // Awalnya cuaca tampil (GPS aktif)
      expect(find.text('Malang'), findsOneWidget);
      expect(find.text('Lokasi Belum Aktif'), findsNothing);

      // Simulasi GPS mati saat background
      location.gpsEnabled = false;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      // Pesan GPS mati tampil
      expect(find.text('Lokasi Belum Aktif'), findsOneWidget);
      expect(find.text('Aktifkan Lokasi'), findsOneWidget);
    });

    testWidgets('GPS aktif kembali memicu pengambilan cuaca otomatis', (
      tester,
    ) async {
      final location = _ControllableLocationService(gpsEnabled: false);
      final weather = FakeWeatherService();

      await tester.pumpWidget(
        _buildApp(weatherService: weather, locationService: location),
      );
      await tester.pumpAndSettle();

      expect(find.text('Lokasi Belum Aktif'), findsOneWidget);
      expect(weather.calls, 0);

      // GPS diaktifkan kembali
      location.gpsEnabled = true;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      // Cuaca otomatis diambil tanpa tombol ditekan
      expect(weather.calls, greaterThan(0));
      expect(find.text('Lokasi Belum Aktif'), findsNothing);
      expect(find.text('Malang'), findsOneWidget);
    });

    testWidgets('Tidak ada duplikasi request saat resume berulang', (
      tester,
    ) async {
      final location = _ControllableLocationService(gpsEnabled: false);
      final weather = FakeWeatherService();

      await tester.pumpWidget(
        _buildApp(weatherService: weather, locationService: location),
      );
      await tester.pumpAndSettle();

      // GPS aktif kembali
      location.gpsEnabled = true;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      final callsAfterFirst = weather.calls;
      expect(callsAfterFirst, 1);

      // Resume lagi tanpa perubahan GPS - tidak boleh request ulang
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      expect(weather.calls, callsAfterFirst);
    });
  });

  group('GPS Detection - Permission', () {
    testWidgets('Permission ditolak menampilkan Coba Lagi', (tester) async {
      final location = _ControllableLocationService(
        error: const LocationFailure(
          LocationFailureReason.permissionDenied,
          'Izin lokasi ditolak.',
        ),
      );

      await tester.pumpWidget(
        _buildApp(
          weatherService: FakeWeatherService(),
          locationService: location,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Izin lokasi ditolak'), findsOneWidget);
      expect(find.text('Coba Lagi'), findsWidgets);
      expect(find.text('Cari Kota Manual'), findsOneWidget);
    });

    testWidgets('Permission ditolak permanen menampilkan Buka Pengaturan', (
      tester,
    ) async {
      final location = _ControllableLocationService(
        error: const LocationFailure(
          LocationFailureReason.permissionDeniedForever,
          'Izin lokasi ditolak permanen.',
        ),
      );

      await tester.pumpWidget(
        _buildApp(
          weatherService: FakeWeatherService(),
          locationService: location,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Izin lokasi ditolak permanen'), findsOneWidget);
      expect(find.text('Buka Pengaturan'), findsOneWidget);
      expect(find.text('Cari Kota Manual'), findsOneWidget);

      await tester.tap(find.text('Buka Pengaturan'));
      await tester.pumpAndSettle();

      expect(location.appSettingsOpenCount, 1);
    });

    testWidgets('Koordinat belum tersedia menampilkan pesan sesuai', (
      tester,
    ) async {
      final location = _ControllableLocationService(
        error: const LocationFailure(
          LocationFailureReason.timeout,
          'Perangkat belum memperoleh koordinat GPS.',
        ),
      );

      await tester.pumpWidget(
        _buildApp(
          weatherService: FakeWeatherService(),
          locationService: location,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Koordinat belum didapat'), findsOneWidget);
      expect(find.text('Lokasi Belum Aktif'), findsNothing);
    });
  });

  group('GPS Detection - Error Kategori', () {
    testWidgets('Error jaringan tidak salah kategori sebagai GPS mati', (
      tester,
    ) async {
      final location = _ControllableLocationService(gpsEnabled: false);

      await tester.pumpWidget(
        _buildApp(
          weatherService: FakeWeatherService(),
          locationService: location,
        ),
      );
      await tester.pumpAndSettle();

      // Manual search dengan error jaringan
      final weatherError = FakeWeatherService(
        error: const NetworkException('Koneksi terputus'),
      );
      await tester.pumpWidget(
        _buildApp(weatherService: weatherError, locationService: location),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Jakarta');
      await tester.tap(find.byIcon(Icons.arrow_forward_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Tidak ada koneksi'), findsOneWidget);
      expect(find.text('Lokasi Belum Aktif'), findsNothing);
    });
  });
}

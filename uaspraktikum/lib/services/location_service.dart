import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';

import '../models/device_location.dart';
import 'app_exception.dart';

/// Pembungkus `geolocator` yang memetakan setiap kegagalan platform menjadi
/// [LocationFailure] dengan pesan yang mudah dimengerti pengguna.
class LocationService {
  const LocationService();

  /// Ambil posisi perangkat saat ini.
  ///
  /// Melempar [LocationFailure] untuk: GPS mati, izin ditolak, izin ditolak
  /// permanen, perangkat tidak memberi koordinat, atau plugin tidak tersedia.
  Future<DeviceLocation> currentPosition() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw const LocationFailure(
          LocationFailureReason.serviceDisabled,
          'Aktifkan layanan lokasi pada perangkat agar kami dapat mendeteksi '
          'posisi Anda dan menampilkan informasi cuaca secara otomatis.',
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        throw const LocationFailure(
          LocationFailureReason.permissionDenied,
          'Izin lokasi ditolak. Cuaca otomatis tidak dapat dipakai, tetapi '
          'pencarian kota manual tetap tersedia.',
        );
      }

      if (permission == LocationPermission.deniedForever) {
        throw const LocationFailure(
          LocationFailureReason.permissionDeniedForever,
          'Izin lokasi ditolak permanen. Buka Pengaturan aplikasi untuk '
          'mengizinkan akses lokasi.',
        );
      }

      try {
        debugPrint('[LocationService] getCurrentPosition starting...');
        final position = await Geolocator.getCurrentPosition(
          locationSettings: AndroidSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 20),
            forceLocationManager: true, // Bypass GMS fused for emulator/native
          ),
        ).timeout(const Duration(seconds: 25));
        debugPrint('[LocationService] position: ${position.latitude}, ${position.longitude}');
        return _toDeviceLocation(position);
      } on TimeoutException {
        debugPrint('[LocationService] timeout');
        final lastKnown = await _lastKnownPosition();
        if (lastKnown != null) return lastKnown;
        throw const LocationFailure(
          LocationFailureReason.timeout,
          'Perangkat belum memperoleh koordinat GPS. Coba di area terbuka atau '
          'gunakan pencarian kota manual.',
        );
      } on LocationFailure {
        rethrow;
      } catch (e) {
        debugPrint('[LocationService] error: $e');
        final lastKnown = await _lastKnownPosition();
        if (lastKnown != null) return lastKnown;
        throw const LocationFailure(
          LocationFailureReason.unavailable,
          'Koordinat perangkat tidak dapat dibaca. Gunakan pencarian kota '
          'manual.',
        );
      }
    } on LocationFailure {
      rethrow;
    } on MissingPluginException {
      throw const LocationFailure(
        LocationFailureReason.unavailable,
        'Fitur lokasi tidak tersedia pada perangkat ini. Gunakan pencarian '
        'kota manual.',
      );
    } on PlatformException catch (error) {
      if (error.code == 'LOCATION_SERVICES_DISABLED') {
        throw const LocationFailure(
          LocationFailureReason.serviceDisabled,
          'Aktifkan layanan lokasi pada perangkat agar kami dapat mendeteksi '
          'posisi Anda dan menampilkan informasi cuaca secara otomatis.',
        );
      }
      throw const LocationFailure(
        LocationFailureReason.unavailable,
        'Lokasi tidak dapat dibaca saat ini. Gunakan pencarian kota manual.',
      );
    } catch (_) {
      throw const LocationFailure(
        LocationFailureReason.unavailable,
        'Lokasi tidak dapat dibaca saat ini. Gunakan pencarian kota manual.',
      );
    }
  }

  Future<DeviceLocation?> _lastKnownPosition() async {
    try {
      final last = await Geolocator.getLastKnownPosition();
      if (last == null) return null;
      return _toDeviceLocation(last);
    } catch (_) {
      return null;
    }
  }

  DeviceLocation _toDeviceLocation(Position position) {
    return DeviceLocation(
      latitude: position.latitude,
      longitude: position.longitude,
      accuracy: position.accuracy,
    );
  }

  Future<void> openLocationSettings() async {
    try {
      await Geolocator.openLocationSettings();
    } catch (_) {
      // Diabaikan: perangkat mungkin tidak mendukung pengaturan ini.
    }
  }

  Future<void> openAppSettings() async {
    try {
      await Geolocator.openAppSettings();
    } catch (_) {
      // Diabaikan.
    }
  }

  /// Cek apakah layanan lokasi (GPS) aktif tanpa meminta izin atau koordinat.
  /// Fallback ke `true` jika plugin tidak tersedia agar tidak salah menampilkan
  /// pesan GPS mati pada perangkat/testing yang tidak mendukung pengecekan.
  Future<bool> isLocationServiceEnabled() async {
    try {
      return await Geolocator.isLocationServiceEnabled();
    } catch (_) {
      return true;
    }
  }
}

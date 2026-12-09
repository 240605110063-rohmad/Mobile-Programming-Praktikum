/// Pengaturan notifikasi yang dipilih pengguna.
class NotificationSettings {
  const NotificationSettings({
    // Cuaca
    this.enabled = false,
    this.rainAlerts = true,
    this.clearAlerts = true,
    this.hour = 7,
    this.minute = 0,
    // Salat
    this.prayerEnabled = false,
    this.prayerReminderMinutes = 0, // 0 = tepat waktu, 5/10/15 = menit sebelumnya
    this.prayerFajr = true,
    this.prayerDhuhr = true,
    this.prayerAsr = true,
    this.prayerMaghrib = true,
    this.prayerIsha = true,
    this.prayerSound = true,
    this.prayerVibrate = true,
  });

  // Cuaca
  final bool enabled;
  final bool rainAlerts;
  final bool clearAlerts;

  /// Jam pengingat harian cuaca (0-23).
  final int hour;

  /// Menit pengingat harian cuaca (0-59).
  final int minute;

  // Salat
  /// Master switch untuk notifikasi salat.
  final bool prayerEnabled;

  /// Menit pengingat sebelum waktu salat (0, 5, 10, 15).
  final int prayerReminderMinutes;

  /// Notifikasi per waktu salat.
  final bool prayerFajr;
  final bool prayerDhuhr;
  final bool prayerAsr;
  final bool prayerMaghrib;
  final bool prayerIsha;

  /// Suara & getar untuk notifikasi salat (jika didukung perangkat).
  final bool prayerSound;
  final bool prayerVibrate;

  bool get hasAnyWeatherAlert => rainAlerts || clearAlerts;

  bool get hasAnyPrayerAlert =>
      prayerFajr || prayerDhuhr || prayerAsr || prayerMaghrib || prayerIsha;

  String get reminderLabel =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  String get prayerReminderLabel {
    if (prayerReminderMinutes == 0) return 'Tepat waktu';
    return '$prayerReminderMinutes menit sebelum';
  }

  NotificationSettings copyWith({
    bool? enabled,
    bool? rainAlerts,
    bool? clearAlerts,
    int? hour,
    int? minute,
    bool? prayerEnabled,
    int? prayerReminderMinutes,
    bool? prayerFajr,
    bool? prayerDhuhr,
    bool? prayerAsr,
    bool? prayerMaghrib,
    bool? prayerIsha,
    bool? prayerSound,
    bool? prayerVibrate,
  }) {
    return NotificationSettings(
      enabled: enabled ?? this.enabled,
      rainAlerts: rainAlerts ?? this.rainAlerts,
      clearAlerts: clearAlerts ?? this.clearAlerts,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      prayerEnabled: prayerEnabled ?? this.prayerEnabled,
      prayerReminderMinutes: prayerReminderMinutes ?? this.prayerReminderMinutes,
      prayerFajr: prayerFajr ?? this.prayerFajr,
      prayerDhuhr: prayerDhuhr ?? this.prayerDhuhr,
      prayerAsr: prayerAsr ?? this.prayerAsr,
      prayerMaghrib: prayerMaghrib ?? this.prayerMaghrib,
      prayerIsha: prayerIsha ?? this.prayerIsha,
      prayerSound: prayerSound ?? this.prayerSound,
      prayerVibrate: prayerVibrate ?? this.prayerVibrate,
    );
  }

  Map<String, Object> toMap() => {
    'enabled': enabled,
    'rainAlerts': rainAlerts,
    'clearAlerts': clearAlerts,
    'hour': hour,
    'minute': minute,
    'prayerEnabled': prayerEnabled,
    'prayerReminderMinutes': prayerReminderMinutes,
    'prayerFajr': prayerFajr,
    'prayerDhuhr': prayerDhuhr,
    'prayerAsr': prayerAsr,
    'prayerMaghrib': prayerMaghrib,
    'prayerIsha': prayerIsha,
    'prayerSound': prayerSound,
    'prayerVibrate': prayerVibrate,
  };

  factory NotificationSettings.fromMap(Map<String, Object?> map) {
    return NotificationSettings(
      enabled: map['enabled'] as bool? ?? false,
      rainAlerts: map['rainAlerts'] as bool? ?? true,
      clearAlerts: map['clearAlerts'] as bool? ?? true,
      hour: (map['hour'] as num?)?.toInt() ?? 7,
      minute: (map['minute'] as num?)?.toInt() ?? 0,
      prayerEnabled: map['prayerEnabled'] as bool? ?? false,
      prayerReminderMinutes: (map['prayerReminderMinutes'] as num?)?.toInt() ?? 0,
      prayerFajr: map['prayerFajr'] as bool? ?? true,
      prayerDhuhr: map['prayerDhuhr'] as bool? ?? true,
      prayerAsr: map['prayerAsr'] as bool? ?? true,
      prayerMaghrib: map['prayerMaghrib'] as bool? ?? true,
      prayerIsha: map['prayerIsha'] as bool? ?? true,
      prayerSound: map['prayerSound'] as bool? ?? true,
      prayerVibrate: map['prayerVibrate'] as bool? ?? true,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is NotificationSettings &&
        other.enabled == enabled &&
        other.rainAlerts == rainAlerts &&
        other.clearAlerts == clearAlerts &&
        other.hour == hour &&
        other.minute == minute &&
        other.prayerEnabled == prayerEnabled &&
        other.prayerReminderMinutes == prayerReminderMinutes &&
        other.prayerFajr == prayerFajr &&
        other.prayerDhuhr == prayerDhuhr &&
        other.prayerAsr == prayerAsr &&
        other.prayerMaghrib == prayerMaghrib &&
        other.prayerIsha == prayerIsha &&
        other.prayerSound == prayerSound &&
        other.prayerVibrate == prayerVibrate;
  }

  @override
  int get hashCode => Object.hash(
    enabled, rainAlerts, clearAlerts, hour, minute,
    prayerEnabled, prayerReminderMinutes,
    prayerFajr, prayerDhuhr, prayerAsr, prayerMaghrib, prayerIsha,
    prayerSound, prayerVibrate,
  );
}

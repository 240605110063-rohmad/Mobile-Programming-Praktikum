import 'package:flutter/material.dart';

import '../models/notification_settings.dart';
import '../state/app_state.dart';
import '../ui/app_style.dart';

/// Halaman pengaturan notifikasi cuaca & salat (notifikasi lokal terjadwal).
class NotificationSettingsPage extends StatefulWidget {
  const NotificationSettingsPage({super.key, required this.appState});

  final AppState appState;

  @override
  State<NotificationSettingsPage> createState() =>
      _NotificationSettingsPageState();
}

class _NotificationSettingsPageState extends State<NotificationSettingsPage> {
  bool _busy = false;

  AppState get _state => widget.appState;

  Future<void> _update(NotificationSettings next) async {
    setState(() => _busy = true);
    await _state.applySettings(next);
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _setEnabled(bool value) async {
    if (!value) {
      await _update(_state.settings.copyWith(enabled: false));
      return;
    }

    setState(() => _busy = true);
    final granted = await _state.requestNotificationPermission();
    if (!mounted) return;
    setState(() => _busy = false);

    if (!granted) {
      _showMessage(
        'Izin notifikasi ditolak. Aktifkan izin notifikasi di Pengaturan '
        'aplikasi agar pengingat cuaca dapat muncul.',
      );
      return;
    }
    await _update(_state.settings.copyWith(enabled: true));
  }

  Future<void> _pickReminderTime() async {
    final settings = _state.settings;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: settings.hour, minute: settings.minute),
      helpText: 'Pilih jam pengingat cuaca',
    );
    if (picked == null) return;
    await _update(
      settings.copyWith(hour: picked.hour, minute: picked.minute),
    );
  }

  Future<void> _sendTestNotification() async {
    setState(() => _busy = true);
    final granted = await _state.requestNotificationPermission();
    if (granted) {
      await _state.showTestNotification();
    }
    if (!mounted) return;
    setState(() => _busy = false);
    _showMessage(
      granted
          ? 'Notifikasi uji dikirim. Periksa panel notifikasi perangkat.'
          : 'Izin notifikasi ditolak sehingga notifikasi uji tidak dikirim.',
    );
  }

  Future<void> _setPrayerEnabled(bool value) async {
    if (!value) {
      await _update(_state.settings.copyWith(prayerEnabled: false));
      return;
    }

    setState(() => _busy = true);
    final granted = await _state.requestNotificationPermission();
    if (!mounted) return;
    setState(() => _busy = false);

    if (!granted) {
      _showMessage(
        'Izin notifikasi ditolak. Aktifkan izin notifikasi di Pengaturan '
        'aplikasi agar pengingat salat dapat muncul.',
      );
      return;
    }
    await _update(_state.settings.copyWith(prayerEnabled: true));
  }

  Future<void> _pickPrayerReminderMinutes() async {
    final settings = _state.settings;
    final picked = await showDialog<int>(
      context: context,
      builder: (context) {
        return SimpleDialog(
          title: const Text('Pengingat Sebelum Salat'),
          children: [
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, 0),
              child: const Text('Tepat waktu salat'),
            ),
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, 5),
              child: const Text('5 menit sebelumnya'),
            ),
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, 10),
              child: const Text('10 menit sebelumnya'),
            ),
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, 15),
              child: const Text('15 menit sebelumnya'),
            ),
          ],
        );
      },
    );
    if (picked == null) return;
    await _update(settings.copyWith(prayerReminderMinutes: picked));
  }

  Future<void> _reschedule() async {
    setState(() => _busy = true);
    await _state.refreshWeatherNotifications();
    await _state.refreshPrayerNotifications();
    if (!mounted) return;
    setState(() => _busy = false);
    _showMessage('Jadwal notifikasi berhasil diperbarui.');
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: appGradient),
        child: SafeArea(
          child: ListenableBuilder(
            listenable: _state,
            builder: (context, _) {
              final settings = _state.settings;
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                children: [
                  const Text(
                    'Notifikasi Aplikasi',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Pengingat lokal terjadwal untuk cuaca dan jadwal salat. '
                    'Bukan push notification real-time dari server.',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  const SizedBox(height: 16),
                  _buildSectionHeader('Notifikasi Jadwal Salat', Icons.mosque),
                  const SizedBox(height: 8),
                  _buildPrayerMainCard(settings),
                  const SizedBox(height: 12),
                  _buildPrayerAlertsCard(settings),
                  const SizedBox(height: 12),
                  _buildPrayerStatusCard(settings),
                  const SizedBox(height: 20),
                  _buildSectionHeader('Notifikasi Cuaca', Icons.wb_sunny),
                  const SizedBox(height: 8),
                  _buildMainCard(settings),
                  const SizedBox(height: 12),
                  _buildAlertsCard(settings),
                  const SizedBox(height: 12),
                  _buildStatusCard(settings),
                  const SizedBox(height: 16),
                  _buildActions(settings),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.white, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildPrayerMainCard(NotificationSettings settings) {
    return Material(
      color: Colors.white,
      elevation: 2,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Column(
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: settings.prayerEnabled,
              onChanged: _busy ? null : _setPrayerEnabled,
              title: const Text(
                'Aktifkan notifikasi salat',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                'Pengingat otomatis ketika memasuki waktu salat fardu.',
              ),
              secondary: const Icon(Icons.notifications_active_outlined),
            ),
            const Divider(height: 1),
            ListTile(
              contentPadding: EdgeInsets.zero,
              enabled: !_busy && settings.prayerEnabled,
              onTap: settings.prayerEnabled ? _pickPrayerReminderMinutes : null,
              leading: const Icon(Icons.timer_outlined),
              title: const Text('Waktu pengingat'),
              subtitle: const Text('Opsi pengingat sebelum azan/waktu salat'),
              trailing: Text(
                settings.prayerReminderLabel,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: settings.prayerEnabled ? appPrimaryDark : Colors.grey,
                ),
              ),
            ),
            const Divider(height: 1),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: settings.prayerSound,
              onChanged: settings.prayerEnabled && !_busy
                  ? (value) => _update(settings.copyWith(prayerSound: value))
                  : null,
              title: const Text('Suara notifikasi'),
              secondary: const Icon(Icons.volume_up),
            ),
            const Divider(height: 1),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: settings.prayerVibrate,
              onChanged: settings.prayerEnabled && !_busy
                  ? (value) => _update(settings.copyWith(prayerVibrate: value))
                  : null,
              title: const Text('Getar notifikasi'),
              secondary: const Icon(Icons.vibration),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrayerAlertsCard(NotificationSettings settings) {
    return Material(
      color: Colors.white,
      elevation: 2,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 14, bottom: 4),
              child: Text(
                'Pilihan waktu salat',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: settings.prayerFajr,
              onChanged: settings.prayerEnabled && !_busy
                  ? (value) => _update(settings.copyWith(prayerFajr: value))
                  : null,
              title: const Text('Subuh'),
              secondary: const Icon(Icons.wb_twilight),
            ),
            const Divider(height: 1),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: settings.prayerDhuhr,
              onChanged: settings.prayerEnabled && !_busy
                  ? (value) => _update(settings.copyWith(prayerDhuhr: value))
                  : null,
              title: const Text('Zuhur'),
              secondary: const Icon(Icons.wb_sunny_outlined),
            ),
            const Divider(height: 1),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: settings.prayerAsr,
              onChanged: settings.prayerEnabled && !_busy
                  ? (value) => _update(settings.copyWith(prayerAsr: value))
                  : null,
              title: const Text('Asar'),
              secondary: const Icon(Icons.wb_cloudy_outlined),
            ),
            const Divider(height: 1),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: settings.prayerMaghrib,
              onChanged: settings.prayerEnabled && !_busy
                  ? (value) => _update(settings.copyWith(prayerMaghrib: value))
                  : null,
              title: const Text('Magrib'),
              secondary: const Icon(Icons.nights_stay_outlined),
            ),
            const Divider(height: 1),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: settings.prayerIsha,
              onChanged: settings.prayerEnabled && !_busy
                  ? (value) => _update(settings.copyWith(prayerIsha: value))
                  : null,
              title: const Text('Isya'),
              secondary: const Icon(Icons.bedtime_outlined),
            ),
            const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }

  Widget _buildPrayerStatusCard(NotificationSettings settings) {
    final alerts = _state.scheduledPrayerAlerts;
    final message = _state.prayerScheduleMessage;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: translucentCardDecoration(opacity: 0.2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text(
                settings.prayerEnabled
                    ? 'Pengingat salat aktif (${settings.prayerReminderLabel})'
                    : 'Notifikasi salat dinonaktifkan',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          if (message != null) ...[
            const SizedBox(height: 6),
            Text(
              message,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
          if (alerts.isNotEmpty) ...[
            const SizedBox(height: 8),
            ...alerts.map(
              (alert) => Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.access_time,
                      color: Colors.white70,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${alert.title} • ${_formatTime(alert.day)}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (_state.prayerTimes == null) ...[
            const SizedBox(height: 8),
            const Text(
              'Jadwal salat belum dimuat. Buka halaman Jadwal Salat untuk sinkronisasi.',
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  Widget _buildMainCard(NotificationSettings settings) {
    return Material(
      color: Colors.white,
      elevation: 2,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Column(
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: settings.enabled,
              onChanged: _busy ? null : _setEnabled,
              title: const Text(
                'Aktifkan notifikasi cuaca',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                'Minta izin notifikasi saat pertama kali diaktifkan.',
              ),
              secondary: const Icon(Icons.notifications_active_outlined),
            ),
            const Divider(height: 1),
            ListTile(
              contentPadding: EdgeInsets.zero,
              enabled: !_busy,
              onTap: settings.enabled ? _pickReminderTime : null,
              leading: const Icon(Icons.schedule),
              title: const Text('Jam pengingat'),
              subtitle: const Text('Waktu notifikasi dikirim setiap hari'),
              trailing: Text(
                settings.reminderLabel,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: appPrimaryDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlertsCard(NotificationSettings settings) {
    return Material(
      color: Colors.white,
      elevation: 2,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 14, bottom: 4),
              child: Text(
                'Jenis pengingat',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: settings.rainAlerts,
              onChanged: settings.enabled && !_busy
                  ? (value) => _update(settings.copyWith(rainAlerts: value))
                  : null,
              title: const Text('Peringatan hujan'),
              subtitle: const Text(
                'Ingatkan untuk membawa payung saat prakiraan hujan.',
              ),
              secondary: const Icon(Icons.umbrella),
            ),
            const Divider(height: 1),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: settings.clearAlerts,
              onChanged: settings.enabled && !_busy
                  ? (value) => _update(settings.copyWith(clearAlerts: value))
                  : null,
              title: const Text('Informasi cuaca cerah'),
              subtitle: const Text(
                'Beri tahu saat prakiraan cuaca cerah.',
              ),
              secondary: const Icon(Icons.wb_sunny_outlined),
            ),
            const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(NotificationSettings settings) {
    final alerts = _state.scheduledAlerts;
    final message = _state.scheduleMessage;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: translucentCardDecoration(opacity: 0.2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text(
                settings.enabled
                    ? 'Notifikasi aktif pada ${settings.reminderLabel}'
                    : 'Notifikasi sedang nonaktif',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          if (message != null) ...[
            const SizedBox(height: 6),
            Text(
              message,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
          if (alerts.isNotEmpty) ...[
            const SizedBox(height: 8),
            ...alerts.map(
              (alert) => Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      alert.kind.name == 'rain'
                          ? Icons.water_drop
                          : Icons.wb_sunny,
                      color: Colors.white70,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${alert.title} • ${alert.day.day}/${alert.day.month}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (!_state.hasLocation) ...[
            const SizedBox(height: 8),
            const Text(
              'Lokasi belum tersedia. Buka halaman Cuaca agar pengingat '
              'dapat dijadwalkan sesuai prakiraan.',
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActions(NotificationSettings settings) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _busy ? null : _reschedule,
            icon: const Icon(Icons.event_repeat),
            label: const Text('Jadwalkan Ulang dari Prakiraan Terbaru'),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _busy ? null : _sendTestNotification,
            icon: const Icon(Icons.send, color: Colors.white),
            label: const Text(
              'Kirim Notifikasi Uji',
              style: TextStyle(color: Colors.white),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.white70),
            ),
          ),
        ),
        if (_busy) ...[
          const SizedBox(height: 12),
          const SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white,
            ),
          ),
        ],
      ],
    );
  }
}

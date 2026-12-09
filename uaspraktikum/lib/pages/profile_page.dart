import 'package:flutter/material.dart';

import '../models/user_profile.dart';
import '../services/auth_exception.dart';
import '../services/auth_service.dart';
import '../ui/app_style.dart';

/// Halaman profil akun yang sedang login.
/// Data diambil hanya dari baris public.profiles milik user aktif.
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, this.authService});

  final AuthService? authService;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final AuthService _authService;

  UserProfile? _profile;
  String? _errorMessage;
  bool _isLoading = true;
  bool _isLoggingOut = false;
  bool _isEmpty = false;

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? AuthService();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _isEmpty = false;
    });

    final userId = _authService.currentUser?.id;
    if (userId == null || userId.isEmpty) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _profile = null;
        _isEmpty = true;
      });
      return;
    }

    try {
      final row = await _authService.client
          .from('profiles')
          .select('id,username,full_name,created_at')
          .eq('id', userId)
          .maybeSingle();

      if (!mounted) return;
      if (row == null) {
        setState(() {
          _isLoading = false;
          _profile = null;
          _isEmpty = true;
        });
        return;
      }

      setState(() {
        _isLoading = false;
        _profile = UserProfile.fromMap(Map<String, dynamic>.from(row));
        _isEmpty = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _profile = null;
        _errorMessage = 'Gagal memuat profil. Periksa koneksi lalu coba lagi.';
      });
    }
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text(
          'Sesi Anda akan berakhir dan Anda perlu login kembali '
          'untuk mengakses aplikasi.',
        ),
        actions: [
          TextButton(
            key: const Key('profile_logout_cancel_button'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            key: const Key('profile_logout_confirm_button'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _isLoggingOut = true;
      _errorMessage = null;
    });

    try {
      await _authService.logout();
    } on AuthFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoggingOut = false;
        _errorMessage = e.message;
      });
      return;
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoggingOut = false;
        _errorMessage = 'Gagal keluar dari akun. Silakan coba lagi.';
      });
      return;
    }

    if (!mounted) return;
    setState(() => _isLoggingOut = false);
    // Tidak ada navigasi manual: AuthGate bereaksi terhadap event signedOut.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: appGradient),
        child: SafeArea(
          child: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    key: Key('profile_loading_indicator'),
                    color: Colors.white,
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 20,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 16),
                      if (_errorMessage != null) ...[
                        _buildBanner(
                          key: const Key('profile_error_banner'),
                          message: _errorMessage!,
                          isError: true,
                        ),
                        if (_profile == null) ...[
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              key: const Key('profile_error_retry_button'),
                              onPressed: _isLoading ? null : _loadProfile,
                              icon: const Icon(Icons.refresh, size: 18),
                              label: const Text('Coba lagi'),
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                      ],
                      if (_isEmpty)
                        _buildBanner(
                          key: const Key('profile_empty_state'),
                          message: 'Data profil belum tersedia untuk akun ini.',
                          isError: false,
                        )
                      else if (_profile != null)
                        _buildProfileCard(_profile!),
                      const SizedBox(height: 20),
                      SizedBox(
                        key: const Key('profile_logout_button'),
                        child: ElevatedButton.icon(
                          onPressed: _isLoggingOut ? null : _confirmLogout,
                          icon: _isLoggingOut
                              ? const SizedBox(
                                  key: Key('profile_logout_loading_indicator'),
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: appPrimary,
                                  ),
                                )
                              : const Icon(Icons.logout),
                          label: Text(
                            _isLoggingOut ? 'Memproses...' : 'Logout',
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: appPrimaryDark,
                            disabledBackgroundColor: Colors.white70,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        IconButton(
          key: const Key('profile_back_button'),
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        const SizedBox(width: 6),
        const Text(
          'Profil Akun',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildProfileCard(UserProfile profile) {
    return Container(
      key: const Key('profile_card'),
      decoration: solidCardDecoration(radius: 20),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: appPrimary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.person, color: appPrimary, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.displayName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF19324A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '@${profile.username}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF52677D),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildInfoRow(
            icon: Icons.alternate_email,
            label: 'Username',
            valueKey: const Key('profile_username_value'),
            value: profile.username,
          ),
          if (profile.fullName != null && profile.fullName!.trim().isNotEmpty)
            _buildInfoRow(
              icon: Icons.badge_outlined,
              label: 'Nama lengkap',
              valueKey: const Key('profile_fullname_value'),
              value: profile.fullName!.trim(),
            ),
          if (profile.createdAt != null)
            _buildInfoRow(
              icon: Icons.calendar_today_outlined,
              label: 'Bergabung sejak',
              valueKey: const Key('profile_joined_value'),
              value: _formatDate(profile.createdAt!),
            ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              key: const Key('profile_retry_button'),
              onPressed: _isLoading ? null : _loadProfile,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Muat ulang'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required Key valueKey,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Icon(icon, size: 20, color: appPrimary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF52677D),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  key: valueKey,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF19324A),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBanner({
    required Key key,
    required String message,
    required bool isError,
  }) {
    return Container(
      key: key,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isError ? const Color(0xFFFFEBEE) : const Color(0xFFE3F2FD),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isError ? const Color(0xFFFFCDD2) : const Color(0xFFBBDEFB),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isError ? Icons.error_outline : Icons.info_outline,
            color: isError ? Colors.red.shade700 : appPrimaryDark,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 13,
                color: isError ? const Color(0xFFB71C1C) : appPrimaryDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String raw) {
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return raw;
    return '${parsed.day.toString().padLeft(2, '0')}/'
        '${parsed.month.toString().padLeft(2, '0')}/${parsed.year}';
  }
}

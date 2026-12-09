import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/auth_service.dart';
import '../state/app_state.dart';
import '../ui/app_style.dart';
import 'home_shell.dart';
import 'login_page.dart';

/// Authentication Gate yang menentukan tampilan berdasarkan status session Supabase.
///
/// Menampilkan:
/// 1. [CircularProgressIndicator] saat memulihkan/memeriksa session.
/// 2. [HomeShell] jika terdapat [Session] yang valid.
/// 3. [LoginPage] jika tidak terdapat session.
class AuthGate extends StatefulWidget {
  const AuthGate({
    super.key,
    required this.appState,
    this.authService,
  });

  final AppState appState;

  /// [AuthService] dapat diinjeksi untuk pengujian otomatis.
  final AuthService? authService;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final AuthService _authService;
  late final StreamSubscription<AuthState>? _authSubscription;
  Session? _session;
  bool _isChecking = true;

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? AuthService();
    _initAuth();
  }

  void _initAuth() {
    try {
      _session = _authService.currentSession;
      _isChecking = false;

      _authSubscription = _authService.authStateChanges.listen(
        (data) {
          if (!mounted) return;
          setState(() {
            _session = data.session;
            _isChecking = false;
          });
        },
        onError: (error) {
          if (!mounted) return;
          setState(() {
            _session = null;
            _isChecking = false;
          });
        },
      );
    } catch (_) {
      // Jika terjadi kesalahan inisialisasi session/auth stream,
      // fallback secara aman ke LoginPage.
      _session = null;
      _isChecking = false;
      _authSubscription = null;
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  /// Membersihkan route yang ditumpuk di atas AuthGate (misal ProfilePage
  /// atau RegisterPage) saat status autentikasi berubah.
  void _clearStackedRoutes() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final navigator = Navigator.maybeOf(context);
      if (navigator != null && navigator.canPop()) {
        navigator.popUntil((route) => route.isFirst);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isChecking) {
      return Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(gradient: appGradient),
          child: const Center(
            child: CircularProgressIndicator(
              key: Key('auth_gate_loading_indicator'),
              color: appPrimary,
            ),
          ),
        ),
      );
    }

    if (_session != null) {
      _clearStackedRoutes();

      return HomeShell(
        key: const Key('auth_gate_home_shell'),
        appState: widget.appState,
      );
    }

    _clearStackedRoutes();
    return LoginPage(
      key: const Key('auth_gate_login_page'),
      authService: _authService,
    );
  }
}

import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_exception.dart';

/// Service untuk menangani proses autentikasi (login, register, logout, session)
/// via Supabase Auth dan Edge Functions.
class AuthService {
  AuthService({SupabaseClient? client})
      : _client = client ?? _resolveDefaultClient();

  static SupabaseClient _resolveDefaultClient() {
    try {
      return Supabase.instance.client;
    } catch (_) {
      // Fallback untuk lingkungan test widget murni jika Supabase belum diinisialisasi
      return SupabaseClient(
        'https://fallback.supabase.co',
        'fallback-key',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
      );
    }
  }

  final SupabaseClient _client;

  /// Client Supabase yang sama dipakai untuk query profil pengguna aktif.
  SupabaseClient get client => _client;

  /// Mendapatkan session pengguna yang aktif saat ini.
  Session? get currentSession => _client.auth.currentSession;

  /// Mendapatkan data pengguna yang sedang login saat ini.
  User? get currentUser => _client.auth.currentUser;

  /// Stream perubahan status autentikasi.
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  /// Registrasi pengguna baru menggunakan username, password, dan full_name opsional.
  Future<void> register({
    required String username,
    required String password,
    String? fullName,
  }) async {
    _validateRegisterInputs(username, password);

    final payload = {
      'username': username.trim(),
      'password': password,
      if (fullName != null && fullName.trim().isNotEmpty)
        'full_name': fullName.trim(),
    };

    try {
      final res = await _client.functions.invoke(
        'register-username',
        body: payload,
      );

      await _applySessionFromResponse(res.data);
    } on AuthFailure {
      rethrow;
    } on FunctionException catch (e) {
      throw _mapFunctionException(e, isRegister: true);
    } catch (_) {
      throw const InvalidResponseFailure();
    }
  }

  /// Login menggunakan username dan password.
  Future<void> login({
    required String username,
    required String password,
  }) async {
    _validateLoginInputs(username, password);

    final payload = {
      'username': username.trim(),
      'password': password,
    };

    try {
      final res = await _client.functions.invoke(
        'login-username',
        body: payload,
      );

      await _applySessionFromResponse(res.data);
    } on AuthFailure {
      rethrow;
    } on FunctionException catch (e) {
      throw _mapFunctionException(e, isRegister: false);
    } catch (_) {
      throw const InvalidResponseFailure();
    }
  }

  /// Keluar dari sesi saat ini (logout).
  Future<void> logout() async {
    try {
      await _client.auth.signOut();
    } on AuthException catch (_) {
      throw const ServerFailure();
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  void _validateRegisterInputs(String username, String password) {
    if (username.trim().isEmpty) {
      throw const ValidationFailure('Username wajib diisi');
    }
    if (password.isEmpty) {
      throw const ValidationFailure('Password wajib diisi');
    }
    if (password.length < 8) {
      throw const ValidationFailure('Password minimal 8 karakter');
    }
  }

  void _validateLoginInputs(String username, String password) {
    if (username.trim().isEmpty) {
      throw const ValidationFailure('Username wajib diisi');
    }
    if (password.isEmpty) {
      throw const ValidationFailure('Password wajib diisi');
    }
  }

  Future<void> _applySessionFromResponse(dynamic data) async {
    if (data is! Map) {
      throw const InvalidResponseFailure();
    }

    final sessionData = data['session'] is Map ? data['session'] : data;
    final refreshToken = sessionData['refresh_token'];
    final accessToken = sessionData['access_token'];

    if (refreshToken is! String ||
        refreshToken.isEmpty ||
        accessToken is! String ||
        accessToken.isEmpty) {
      throw const InvalidResponseFailure();
    }

    try {
      await _client.auth.setSession(
        refreshToken,
        accessToken: accessToken,
      );
    } catch (_) {
      throw const InvalidResponseFailure();
    }
  }

  AuthFailure _mapFunctionException(
    FunctionException e, {
    required bool isRegister,
  }) {
    if (e is FunctionsFetchException || e.status == 0) {
      return const NetworkFailure();
    }

    if (e.status == 429) {
      return const RateLimitFailure();
    }

    if (e.status == 409) {
      return const UsernameTakenFailure();
    }

    if (e.status == 400 || e.status == 422) {
      final details = e.details;
      if (details is Map) {
        final code = details['code']?.toString().toLowerCase() ?? '';
        final error = details['error']?.toString().toLowerCase() ?? '';
        final msg = details['message']?.toString().toLowerCase() ?? '';

        if (code.contains('already') ||
            code.contains('exists') ||
            code.contains('taken') ||
            error.contains('already') ||
            error.contains('exists') ||
            error.contains('taken') ||
            msg.contains('already') ||
            msg.contains('exists') ||
            msg.contains('taken')) {
          return const UsernameTakenFailure();
        }

        if (code.contains('invalid') ||
            code.contains('credential') ||
            error.contains('invalid') ||
            error.contains('credential') ||
            msg.contains('invalid') ||
            msg.contains('credential')) {
          return const InvalidCredentialsFailure();
        }
      }

      if (isRegister) {
        return const UsernameTakenFailure();
      }
      return const InvalidCredentialsFailure();
    }

    if (e.status == 401 || e.status == 403) {
      return const InvalidCredentialsFailure();
    }

    if (e.status >= 500 || e is FunctionsRelayException) {
      return const ServerFailure();
    }

    return const InvalidResponseFailure();
  }
}
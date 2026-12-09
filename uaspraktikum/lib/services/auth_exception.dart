/// Jenis kegagalan autentikasi.
enum AuthFailureKind {
  validation,
  usernameTaken,
  invalidCredentials,
  rateLimit,
  network,
  server,
  invalidResponse,
  unknown,
}

/// Base sealed class untuk kegagalan autentikasi.
sealed class AuthFailure implements Exception {
  const AuthFailure(this.kind, this.message);
  final AuthFailureKind kind;
  final String message;

  @override
  String toString() => message;
}

// Implementasi kegagalan spesifik sesuai kontrak.

class ValidationFailure extends AuthFailure {
  const ValidationFailure(String message)
    : super(AuthFailureKind.validation, message);
}

class UsernameTakenFailure extends AuthFailure {
  const UsernameTakenFailure()
    : super(AuthFailureKind.usernameTaken, 'Username sudah digunakan');
}

class InvalidCredentialsFailure extends AuthFailure {
  const InvalidCredentialsFailure()
    : super(AuthFailureKind.invalidCredentials, 'Username atau password salah');
}

class RateLimitFailure extends AuthFailure {
  const RateLimitFailure()
    : super(AuthFailureKind.rateLimit, 'Terlalu banyak percobaan. Coba lagi nanti');
}

class NetworkFailure extends AuthFailure {
  const NetworkFailure()
    : super(AuthFailureKind.network, 'Periksa koneksi internet');
}

class ServerFailure extends AuthFailure {
  const ServerFailure()
    : super(AuthFailureKind.server, 'Layanan autentikasi sedang bermasalah');
}

class InvalidResponseFailure extends AuthFailure {
  const InvalidResponseFailure()
    : super(
        AuthFailureKind.invalidResponse,
        'Terjadi kesalahan saat memproses autentikasi',
      );
}
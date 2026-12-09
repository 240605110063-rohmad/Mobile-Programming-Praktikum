import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uaspraktikum/services/auth_exception.dart';
import 'package:uaspraktikum/services/auth_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Helper untuk membuat dummy JWT token yang valid formatnya
  String makeJwt({int? exp}) {
    final header = base64Url
        .encode(utf8.encode('{"alg":"HS256","typ":"JWT"}'))
        .replaceAll('=', '');
    final payloadMap = {
      'sub': '12345678-1234-1234-1234-1234567890ab',
      'aud': 'authenticated',
      'role': 'authenticated',
      'exp': exp ?? (DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600),
      'iat': DateTime.now().millisecondsSinceEpoch ~/ 1000,
    };
    final payload = base64Url
        .encode(utf8.encode(jsonEncode(payloadMap)))
        .replaceAll('=', '');
    final sig = base64Url
        .encode(utf8.encode('valid_signature_123456'))
        .replaceAll('=', '');
    return '$header.$payload.$sig';
  }

  SupabaseClient createMockClient(MockClientHandler handler) {
    return SupabaseClient(
      'https://example.supabase.co',
      'anon-key',
      httpClient: MockClient(handler),
    );
  }

  group('AuthService Validation Tests', () {
    test('1. Validasi username kosong pada registrasi', () async {
      final authService = AuthService(
        client: createMockClient((_) async => http.Response('{}', 200)),
      );

      expect(
        () => authService.register(username: '', password: 'password123'),
        throwsA(
          isA<ValidationFailure>().having(
            (e) => e.message,
            'message',
            'Username wajib diisi',
          ),
        ),
      );

      expect(
        () => authService.register(username: '   ', password: 'password123'),
        throwsA(
          isA<ValidationFailure>().having(
            (e) => e.message,
            'message',
            'Username wajib diisi',
          ),
        ),
      );
    });

    test('2. Validasi password kosong pada registrasi dan login', () async {
      final authService = AuthService(
        client: createMockClient((_) async => http.Response('{}', 200)),
      );

      expect(
        () => authService.register(username: 'user1', password: ''),
        throwsA(
          isA<ValidationFailure>().having(
            (e) => e.message,
            'message',
            'Password wajib diisi',
          ),
        ),
      );

      expect(
        () => authService.login(username: 'user1', password: ''),
        throwsA(
          isA<ValidationFailure>().having(
            (e) => e.message,
            'message',
            'Password wajib diisi',
          ),
        ),
      );
    });

    test(
      '3. Validasi password kurang dari 8 karakter saat registrasi',
      () async {
        final authService = AuthService(
          client: createMockClient((_) async => http.Response('{}', 200)),
        );

        expect(
          () => authService.register(username: 'user1', password: '1234567'),
          throwsA(
            isA<ValidationFailure>().having(
              (e) => e.message,
              'message',
              'Password minimal 8 karakter',
            ),
          ),
        );
      },
    );
  });

  group('AuthService Flow & Mock HTTP Tests', () {
    test('4. Registrasi berhasil', () async {
      final jwt = makeJwt();
      final client = createMockClient((request) async {
        if (request.url.path.contains('register-username')) {
          return http.Response(
            jsonEncode({
              'session': {
                'access_token': jwt,
                'refresh_token': 'refresh-token-123',
                'token_type': 'bearer',
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path.contains('/auth/v1/user')) {
          return http.Response(
            jsonEncode({
              'id': '12345678-1234-1234-1234-1234567890ab',
              'aud': 'authenticated',
              'role': 'authenticated',
              'email': 'synthetic@domain.internal',
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('Not Found', 404);
      });

      final authService = AuthService(client: client);
      await authService.register(
        username: 'new_user',
        password: 'password123',
        fullName: 'New User',
      );

      expect(authService.currentSession?.accessToken, jwt);
    });

    test('5. Login berhasil', () async {
      final jwt = makeJwt();
      final client = createMockClient((request) async {
        if (request.url.path.contains('login-username')) {
          return http.Response(
            jsonEncode({
              'access_token': jwt,
              'refresh_token': 'refresh-token-123',
              'token_type': 'bearer',
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path.contains('/auth/v1/user')) {
          return http.Response(
            jsonEncode({
              'id': '12345678-1234-1234-1234-1234567890ab',
              'aud': 'authenticated',
              'role': 'authenticated',
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('Not Found', 404);
      });

      final authService = AuthService(client: client);
      await authService.login(username: 'new_user', password: 'password123');

      expect(authService.currentSession?.accessToken, jwt);
    });

    test('6. Username sudah digunakan', () async {
      final client = createMockClient((request) async {
        return http.Response(
          jsonEncode({'error': 'Username already taken'}),
          409,
          headers: {'content-type': 'application/json'},
        );
      });

      final authService = AuthService(client: client);

      expect(
        () => authService.register(
          username: 'existing_user',
          password: 'password123',
        ),
        throwsA(
          isA<UsernameTakenFailure>().having(
            (e) => e.message,
            'message',
            'Username sudah digunakan',
          ),
        ),
      );
    });

    test('7. Username atau password salah saat login', () async {
      final client = createMockClient((request) async {
        return http.Response(
          jsonEncode({'error': 'Invalid credentials'}),
          401,
          headers: {'content-type': 'application/json'},
        );
      });

      final authService = AuthService(client: client);

      expect(
        () =>
            authService.login(username: 'any_user', password: 'wrongpassword'),
        throwsA(
          isA<InvalidCredentialsFailure>().having(
            (e) => e.message,
            'message',
            'Username atau password salah',
          ),
        ),
      );
    });

    test('8. Rate limit', () async {
      final client = createMockClient((request) async {
        return http.Response(
          'Too Many Requests',
          429,
          headers: {'content-type': 'text/plain'},
        );
      });

      final authService = AuthService(client: client);

      expect(
        () => authService.login(username: 'user1', password: 'password123'),
        throwsA(
          isA<RateLimitFailure>().having(
            (e) => e.message,
            'message',
            'Terlalu banyak percobaan. Coba lagi nanti',
          ),
        ),
      );
    });

    test('9. Kegagalan jaringan', () async {
      final client = createMockClient((request) async {
        throw http.ClientException('Connection failed');
      });

      final authService = AuthService(client: client);

      expect(
        () => authService.login(username: 'user1', password: 'password123'),
        throwsA(
          isA<NetworkFailure>().having(
            (e) => e.message,
            'message',
            'Periksa koneksi internet',
          ),
        ),
      );
    });

    test('10. Response session tidak valid', () async {
      final client = createMockClient((request) async {
        return http.Response(
          jsonEncode({'invalid': 'payload'}),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final authService = AuthService(client: client);

      expect(
        () => authService.login(username: 'user1', password: 'password123'),
        throwsA(
          isA<InvalidResponseFailure>().having(
            (e) => e.message,
            'message',
            'Terjadi kesalahan saat memproses autentikasi',
          ),
        ),
      );
    });

    test('11. Logout', () async {
      var logoutCalled = false;
      final jwt = makeJwt();
      final client = createMockClient((request) async {
        if (request.url.path.contains('/auth/v1/user')) {
          return http.Response(
            jsonEncode({
              'id': '12345678-1234-1234-1234-1234567890ab',
              'aud': 'authenticated',
              'role': 'authenticated',
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path.contains('/auth/v1/logout')) {
          logoutCalled = true;
          return http.Response('', 204);
        }
        return http.Response('', 200);
      });

      // Set active session first so signOut invokes server endpoint
      await client.auth.setSession('mock-refresh-token', accessToken: jwt);

      final authService = AuthService(client: client);
      await authService.logout();

      expect(logoutCalled, isTrue);
      expect(authService.currentSession, isNull);
    });

    test(
      '12. Tidak ada synthetic email atau token yang bocor dalam pesan error',
      () async {
        final client = createMockClient((request) async {
          return http.Response(
            jsonEncode({
              'error': 'Error with synthetic-user@domain.internal and token abcdef123456',
              'code': 'already_exists',
            }),
            400,
            headers: {'content-type': 'application/json'},
          );
        });

        final authService = AuthService(client: client);

        try {
          await authService.register(
            username: 'user1',
            password: 'password123',
          );
          fail('Should throw exception');
        } on AuthFailure catch (e) {
          expect(e.message.contains('synthetic-user@domain.internal'), isFalse);
          expect(e.message.contains('abcdef123456'), isFalse);
          expect(e.message, 'Username sudah digunakan');
        }
      },
    );
  });
}

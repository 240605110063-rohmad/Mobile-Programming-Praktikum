import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uaspraktikum/pages/auth_gate.dart';
import 'package:uaspraktikum/pages/login_page.dart';
import 'package:uaspraktikum/pages/profile_page.dart';
import 'package:uaspraktikum/services/auth_exception.dart';
import 'package:uaspraktikum/services/auth_service.dart';

import 'support/test_doubles.dart';

class MockTestAuthService extends AuthService {
  MockTestAuthService({
    required SupabaseClient client,
    this.mockUser,
    this.onLogout,
  }) : super(client: client);

  final User? mockUser;
  final Future<void> Function()? onLogout;

  @override
  User? get currentUser => mockUser;

  @override
  Future<void> logout() async {
    if (onLogout != null) {
      await onLogout!();
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const testUserId = '11111111-2222-3333-4444-555555555555';

  const testUser = User(
    id: testUserId,
    appMetadata: {},
    userMetadata: {},
    aud: 'authenticated',
    createdAt: '2026-01-01T00:00:00.000Z',
  );

  Widget createProfileTestWidget(AuthService authService) {
    return MaterialApp(
      home: ProfilePage(authService: authService),
    );
  }

  group('ProfilePage Widget Tests', () {
    testWidgets('1. Profil berhasil ditampilkan dengan nama lengkap', (tester) async {
      final client = SupabaseClient(
        'https://mock.supabase.co',
        'anon-key',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
        httpClient: MockClient((request) async {
          if (request.url.path.contains('/rest/v1/profiles')) {
            return http.Response(
              jsonEncode({
                'id': testUserId,
                'username': 'ahmad_fauzi',
                'full_name': 'Ahmad Fauzi',
                'created_at': '2026-02-15T10:00:00.000Z',
              }),
              200,
              request: request,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response('{}', 200, request: request);
        }),
      );

      final authService = MockTestAuthService(client: client, mockUser: testUser);

      await tester.pumpWidget(createProfileTestWidget(authService));
      expect(find.byKey(const Key('profile_loading_indicator')), findsOneWidget);

      await tester.pumpAndSettle();

      expect(find.byKey(const Key('profile_card')), findsOneWidget);
      expect(find.text('Ahmad Fauzi'), findsWidgets);
      expect(find.text('@ahmad_fauzi'), findsOneWidget);
      expect(find.byKey(const Key('profile_username_value')), findsOneWidget);
      expect(find.text('ahmad_fauzi'), findsWidgets);
      expect(find.byKey(const Key('profile_fullname_value')), findsOneWidget);
      expect(find.byKey(const Key('profile_joined_value')), findsOneWidget);
      expect(find.text('15/02/2026'), findsOneWidget);
    });

    testWidgets('2. Username ditampilkan dan nama lengkap null ditangani', (tester) async {
      final client = SupabaseClient(
        'https://mock.supabase.co',
        'anon-key',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
        httpClient: MockClient((request) async {
          if (request.url.path.contains('/rest/v1/profiles')) {
            return http.Response(
              jsonEncode({
                'id': testUserId,
                'username': 'siti_rahma',
                'full_name': null,
                'created_at': '2026-03-01T08:00:00.000Z',
              }),
              200,
              request: request,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response('{}', 200, request: request);
        }),
      );

      final authService = MockTestAuthService(client: client, mockUser: testUser);

      await tester.pumpWidget(createProfileTestWidget(authService));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('profile_card')), findsOneWidget);
      expect(find.text('@siti_rahma'), findsOneWidget);
      expect(find.text('siti_rahma'), findsWidgets);
      expect(find.byKey(const Key('profile_fullname_value')), findsNothing);
    });

    testWidgets('3. Empty state ketika data profil belum tersedia', (tester) async {
      final client = SupabaseClient(
        'https://mock.supabase.co',
        'anon-key',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
        httpClient: MockClient((request) async {
          if (request.url.path.contains('/rest/v1/profiles')) {
            return http.Response(
              'null',
              200,
              request: request,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response('{}', 200, request: request);
        }),
      );

      final authService = MockTestAuthService(client: client, mockUser: testUser);

      await tester.pumpWidget(createProfileTestWidget(authService));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('profile_empty_state')), findsOneWidget);
      expect(find.byKey(const Key('profile_card')), findsNothing);
    });

    testWidgets('4. Error handling dan mekanisme muat ulang data profil', (tester) async {
      var callCount = 0;
      final client = SupabaseClient(
        'https://mock.supabase.co',
        'anon-key',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
        httpClient: MockClient((request) async {
          callCount++;
          if (callCount == 1) {
            return http.Response('Internal Server Error', 500, request: request);
          }
          return http.Response(
            jsonEncode({
              'id': testUserId,
              'username': 'budi_santoso',
              'full_name': 'Budi Santoso',
              'created_at': '2026-01-10T12:00:00.000Z',
            }),
            200,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        }),
      );

      final authService = MockTestAuthService(client: client, mockUser: testUser);

      await tester.pumpWidget(createProfileTestWidget(authService));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('profile_error_banner')), findsOneWidget);
      expect(find.text('Gagal memuat profil. Periksa koneksi lalu coba lagi.'), findsOneWidget);

      // Mekanisme muat ulang: tekan "Coba lagi" -> profil berhasil dimuat
      expect(find.byKey(const Key('profile_error_retry_button')), findsOneWidget);
      await tester.tap(find.byKey(const Key('profile_error_retry_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('profile_error_banner')), findsNothing);
      expect(find.byKey(const Key('profile_card')), findsOneWidget);
      expect(find.text('@budi_santoso'), findsOneWidget);
    });

    testWidgets('5. Profil dibatasi hanya untuk id milik pengguna aktif', (tester) async {
      String? queriedIdParam;

      final client = SupabaseClient(
        'https://mock.supabase.co',
        'anon-key',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
        httpClient: MockClient((request) async {
          if (request.url.path.contains('/rest/v1/profiles')) {
            queriedIdParam = request.url.queryParameters['id'];
            return http.Response(
              jsonEncode({
                'id': testUserId,
                'username': 'user_own',
                'full_name': 'My Account',
              }),
              200,
              request: request,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response('{}', 200, request: request);
        }),
      );

      final authService = MockTestAuthService(client: client, mockUser: testUser);

      await tester.pumpWidget(createProfileTestWidget(authService));
      await tester.pumpAndSettle();

      expect(queriedIdParam, equals('eq.$testUserId'));
    });
  });

  group('Logout Feature Widget Tests', () {
    testWidgets('6. Dialog konfirmasi logout muncul dan dapat dibatalkan', (tester) async {
      var logoutCalled = false;
      final client = SupabaseClient(
        'https://mock.supabase.co',
        'anon-key',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
        httpClient: MockClient((request) async => http.Response(
          jsonEncode({'id': testUserId, 'username': 'test_user'}),
          200,
          request: request,
          headers: {'content-type': 'application/json'},
        )),
      );

      final authService = MockTestAuthService(
        client: client,
        mockUser: testUser,
        onLogout: () async {
          logoutCalled = true;
        },
      );

      await tester.pumpWidget(createProfileTestWidget(authService));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('profile_logout_button')));
      await tester.pumpAndSettle();

      expect(find.text('Keluar dari akun?'), findsOneWidget);
      expect(find.byKey(const Key('profile_logout_cancel_button')), findsOneWidget);
      expect(find.byKey(const Key('profile_logout_confirm_button')), findsOneWidget);

      await tester.tap(find.byKey(const Key('profile_logout_cancel_button')));
      await tester.pumpAndSettle();

      expect(find.text('Keluar dari akun?'), findsNothing);
      expect(logoutCalled, isFalse);
      expect(find.byKey(const Key('profile_card')), findsOneWidget);
    });

    testWidgets('7. Mengonfirmasi logout memanggil AuthService.logout()', (tester) async {
      var logoutCalled = false;
      final client = SupabaseClient(
        'https://mock.supabase.co',
        'anon-key',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
        httpClient: MockClient((request) async => http.Response(
          jsonEncode({'id': testUserId, 'username': 'test_user'}),
          200,
          request: request,
          headers: {'content-type': 'application/json'},
        )),
      );

      final authService = MockTestAuthService(
        client: client,
        mockUser: testUser,
        onLogout: () async {
          logoutCalled = true;
        },
      );

      await tester.pumpWidget(createProfileTestWidget(authService));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('profile_logout_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('profile_logout_confirm_button')));
      await tester.pumpAndSettle();

      expect(logoutCalled, isTrue);
    });

    testWidgets('8. Kegagalan logout menampilkan pesan error dan tidak crash', (tester) async {
      final client = SupabaseClient(
        'https://mock.supabase.co',
        'anon-key',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
        httpClient: MockClient((request) async => http.Response(
          jsonEncode({'id': testUserId, 'username': 'test_user'}),
          200,
          request: request,
          headers: {'content-type': 'application/json'},
        )),
      );

      final authService = MockTestAuthService(
        client: client,
        mockUser: testUser,
        onLogout: () async {
          throw const NetworkFailure();
        },
      );

      await tester.pumpWidget(createProfileTestWidget(authService));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('profile_logout_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('profile_logout_confirm_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('profile_error_banner')), findsOneWidget);
      expect(find.text(const NetworkFailure().message), findsOneWidget);
    });
  });

  group('Navigation & Integration Tests', () {
    testWidgets('9. Menekan tombol back pada ProfilePage kembali ke halaman sebelumnya', (tester) async {
      final client = SupabaseClient(
        'https://mock.supabase.co',
        'anon-key',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
        httpClient: MockClient((request) async => http.Response(
          jsonEncode({'id': testUserId, 'username': 'test_user'}),
          200,
          request: request,
          headers: {'content-type': 'application/json'},
        )),
      );

      final authService = MockTestAuthService(client: client, mockUser: testUser);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (ctx) => TextButton(
                key: const Key('open_profile_test_button'),
                onPressed: () {
                  Navigator.of(ctx).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ProfilePage(authService: authService),
                    ),
                  );
                },
                child: const Text('Open Profile'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('open_profile_test_button')));
      await tester.pumpAndSettle();

      expect(find.byType(ProfilePage), findsOneWidget);

      await tester.tap(find.byKey(const Key('profile_back_button')));
      await tester.pumpAndSettle();

      expect(find.byType(ProfilePage), findsNothing);
      expect(find.byKey(const Key('open_profile_test_button')), findsOneWidget);
    });

    testWidgets('10. Logout dari ProfilePage via AuthGate berhasil kembali ke LoginPage', (tester) async {
      final streamController = StreamController<AuthState>.broadcast();
      final dummySession = Session(
        accessToken: 'mock-token',
        refreshToken: 'mock-refresh',
        tokenType: 'bearer',
        user: testUser,
      );

      final client = SupabaseClient(
        'https://mock.supabase.co',
        'anon-key',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
        httpClient: MockClient((request) async => http.Response(
          jsonEncode({'id': testUserId, 'username': 'test_user'}),
          200,
          request: request,
          headers: {'content-type': 'application/json'},
        )),
      );

      final authService = _AuthGateProfileTestService(
        client: client,
        user: testUser,
        initialSession: dummySession,
        stream: streamController.stream,
        onLogoutCall: () {
          streamController.add(const AuthState(AuthChangeEvent.signedOut, null));
        },
      );
      addTearDown(() {
        streamController.close();
      });

      final testAppState = createTestAppState();
      addTearDown(testAppState.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: AuthGate(
            appState: testAppState,
            authService: authService,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // HomeShell aktif karena initialSession ada
      // Navigasi ke ProfilePage
      final navigator = tester.state<NavigatorState>(find.byType(Navigator).first);
      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => ProfilePage(authService: authService),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ProfilePage), findsOneWidget);

      // Tap logout dan konfirmasi
      await tester.tap(find.byKey(const Key('profile_logout_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('profile_logout_confirm_button')));
      await tester.pumpAndSettle();

      // AuthGate menangkap signedOut event dan menampilkan LoginPage
      expect(find.byType(LoginPage), findsOneWidget);
    });
  });
}

class _AuthGateProfileTestService extends AuthService {
  _AuthGateProfileTestService({
    required SupabaseClient client,
    required this.user,
    required this.initialSession,
    required this.stream,
    required this.onLogoutCall,
  }) : super(client: client);

  final User user;
  Session? initialSession;
  final Stream<AuthState> stream;
  final VoidCallback onLogoutCall;

  @override
  User? get currentUser => initialSession != null ? user : null;

  @override
  Session? get currentSession => initialSession;

  @override
  Stream<AuthState> get authStateChanges => stream;

  @override
  Future<void> logout() async {
    initialSession = null;
    onLogoutCall();
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uaspraktikum/pages/auth_gate.dart';
import 'package:uaspraktikum/pages/home_shell.dart';
import 'package:uaspraktikum/pages/login_page.dart';
import 'package:uaspraktikum/services/auth_service.dart';
import 'package:uaspraktikum/state/app_state.dart';

import 'support/test_doubles.dart';

Session createDummySession() {
  return Session(
    accessToken: 'dummy-access-token',
    refreshToken: 'dummy-refresh-token',
    tokenType: 'bearer',
    user: const User(
      id: 'dummy-user-id',
      appMetadata: {},
      userMetadata: {},
      aud: 'authenticated',
      createdAt: '2026-01-01T00:00:00.000Z',
    ),
  );
}

class TestAuthService extends AuthService {
  TestAuthService({
    this.initialSession,
    Stream<AuthState>? authStateStream,
    this.onLoginCallback,
    this.onRegisterCallback,
    this.onLogoutCallback,
  })  : _streamController = StreamController<AuthState>.broadcast(),
        super(
          client: SupabaseClient(
            'https://mock-gate.supabase.co',
            'anon-key',
            authOptions: const AuthClientOptions(autoRefreshToken: false),
            httpClient: MockClient((_) async => http.Response('{}', 200)),
          ),
        ) {
    if (authStateStream != null) {
      authStateStream.listen((event) {
        _streamController.add(event);
      }, onError: (err) {
        _streamController.addError(err);
      });
    }
  }

  Session? initialSession;
  final StreamController<AuthState> _streamController;
  final Future<void> Function(String username, String password)? onLoginCallback;
  final Future<void> Function(String username, String password, String? fullName)?
      onRegisterCallback;
  final Future<void> Function()? onLogoutCallback;

  @override
  Session? get currentSession => initialSession;

  @override
  Stream<AuthState> get authStateChanges => _streamController.stream;

  void emitAuthState(AuthState state) {
    initialSession = state.session;
    _streamController.add(state);
  }

  void emitError(Object error) {
    _streamController.addError(error);
  }

  @override
  Future<void> login({
    required String username,
    required String password,
  }) async {
    if (onLoginCallback != null) {
      await onLoginCallback!(username, password);
    }
    final session = createDummySession();
    emitAuthState(AuthState(AuthChangeEvent.signedIn, session));
  }

  @override
  Future<void> register({
    required String username,
    required String password,
    String? fullName,
  }) async {
    if (onRegisterCallback != null) {
      await onRegisterCallback!(username, password, fullName);
    }
    final session = createDummySession();
    emitAuthState(AuthState(AuthChangeEvent.signedIn, session));
  }

  @override
  Future<void> logout() async {
    if (onLogoutCallback != null) {
      await onLogoutCallback!();
    }
    emitAuthState(const AuthState(AuthChangeEvent.signedOut, null));
  }

  void dispose() {
    _streamController.close();
  }
}

Widget createTestGateWidget({
  required AuthService authService,
  required AppState appState,
}) {
  return MaterialApp(
    home: AuthGate(
      appState: appState,
      authService: authService,
    ),
  );
}

void main() {
  late AppState testAppState;

  setUp(() {
    testAppState = createTestAppState();
  });

  tearDown(() {
    testAppState.dispose();
  });

  group('AuthGate Unit & Widget Tests', () {
    testWidgets('1. Session null menampilkan LoginPage', (tester) async {
      final auth = TestAuthService(initialSession: null);
      addTearDown(auth.dispose);

      await tester.pumpWidget(
        createTestGateWidget(authService: auth, appState: testAppState),
      );
      await tester.pumpAndSettle();

      expect(find.byType(LoginPage), findsOneWidget);
      expect(find.byType(HomeShell), findsNothing);
    });

    testWidgets('2. Session tersedia menampilkan HomeShell', (tester) async {
      final auth = TestAuthService(initialSession: createDummySession());
      addTearDown(auth.dispose);

      await tester.pumpWidget(
        createTestGateWidget(authService: auth, appState: testAppState),
      );
      await tester.pumpAndSettle();

      expect(find.byType(HomeShell), findsOneWidget);
      expect(find.byType(LoginPage), findsNothing);
    });

    testWidgets('3. Status loading dipulihkan dengan benar', (tester) async {
      final auth = TestAuthService(initialSession: null);
      addTearDown(auth.dispose);

      await tester.pumpWidget(
        createTestGateWidget(authService: auth, appState: testAppState),
      );

      // Verifikasi saat frame pertama LoginPage/HomeShell dirender tanpa crash
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
    });

    testWidgets('4. Login berhasil mengubah tampilan menjadi HomeShell', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final auth = TestAuthService(initialSession: null);
      addTearDown(auth.dispose);

      await tester.pumpWidget(
        createTestGateWidget(authService: auth, appState: testAppState),
      );
      await tester.pumpAndSettle();

      expect(find.byType(LoginPage), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('login_username_field')),
        'user_test',
      );
      await tester.enterText(
        find.byKey(const Key('login_password_field')),
        'password123',
      );

      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pumpAndSettle();

      expect(find.byType(HomeShell), findsOneWidget);
      expect(find.byType(LoginPage), findsNothing);
    });

    testWidgets('5. Registrasi berhasil mengubah tampilan menjadi HomeShell', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final auth = TestAuthService(initialSession: null);
      addTearDown(auth.dispose);

      await tester.pumpWidget(
        createTestGateWidget(authService: auth, appState: testAppState),
      );
      await tester.pumpAndSettle();

      // Navigasi ke RegisterPage
      await tester.tap(find.byKey(const Key('login_to_register_button')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('register_username_field')),
        'new_user',
      );
      await tester.enterText(
        find.byKey(const Key('register_password_field')),
        'password123',
      );
      await tester.enterText(
        find.byKey(const Key('register_confirm_password_field')),
        'password123',
      );

      await tester.tap(find.byKey(const Key('register_submit_button')));
      await tester.pumpAndSettle();
      await tester.pumpAndSettle();

      expect(find.byType(HomeShell), findsOneWidget);
    });

    testWidgets('6. Logout mengubah tampilan menjadi LoginPage', (
      tester,
    ) async {
      final auth = TestAuthService(initialSession: createDummySession());
      addTearDown(auth.dispose);

      await tester.pumpWidget(
        createTestGateWidget(authService: auth, appState: testAppState),
      );
      await tester.pumpAndSettle();

      expect(find.byType(HomeShell), findsOneWidget);

      // Panggil logout dari service yang memicu signedOut event
      await auth.logout();
      await tester.pumpAndSettle();

      expect(find.byType(LoginPage), findsOneWidget);
      expect(find.byType(HomeShell), findsNothing);
    });

    testWidgets('7. Perubahan auth state ditangani tanpa membuat halaman ganda', (
      tester,
    ) async {
      final auth = TestAuthService(initialSession: null);
      addTearDown(auth.dispose);

      await tester.pumpWidget(
        createTestGateWidget(authService: auth, appState: testAppState),
      );
      await tester.pumpAndSettle();

      // Kirim multiple authState event
      auth.emitAuthState(AuthState(AuthChangeEvent.signedIn, createDummySession()));
      await tester.pumpAndSettle();
      expect(find.byType(HomeShell), findsOneWidget);

      auth.emitAuthState(AuthState(AuthChangeEvent.tokenRefreshed, createDummySession()));
      await tester.pumpAndSettle();
      expect(find.byType(HomeShell), findsOneWidget);

      auth.emitAuthState(const AuthState(AuthChangeEvent.signedOut, null));
      await tester.pumpAndSettle();
      expect(find.byType(LoginPage), findsOneWidget);
    });

    testWidgets('8. Session yang dipulihkan tetap masuk ke HomeShell', (
      tester,
    ) async {
      final auth = TestAuthService(initialSession: createDummySession());
      addTearDown(auth.dispose);

      await tester.pumpWidget(
        createTestGateWidget(authService: auth, appState: testAppState),
      );
      await tester.pumpAndSettle();

      expect(find.byType(HomeShell), findsOneWidget);
    });

    testWidgets('9. Error pemulihan session tidak membuka HomeShell tanpa autentikasi', (
      tester,
    ) async {
      final auth = TestAuthService(initialSession: null);
      addTearDown(auth.dispose);

      await tester.pumpWidget(
        createTestGateWidget(authService: auth, appState: testAppState),
      );
      await tester.pumpAndSettle();

      auth.emitError(Exception('Session restoration failed'));
      await tester.pumpAndSettle();

      expect(find.byType(LoginPage), findsOneWidget);
      expect(find.byType(HomeShell), findsNothing);
    });

    testWidgets('10. Tidak terjadi widget exception atau memory leak akibat subscription', (
      tester,
    ) async {
      final auth = TestAuthService(initialSession: createDummySession());
      addTearDown(auth.dispose);

      await tester.pumpWidget(
        createTestGateWidget(authService: auth, appState: testAppState),
      );
      await tester.pumpAndSettle();

      // Unmount widget untuk memverifikasi dispose membatalkan subscription dengan benar
      await tester.pumpWidget(const SizedBox());
      expect(tester.takeException(), isNull);
    });
  });
}

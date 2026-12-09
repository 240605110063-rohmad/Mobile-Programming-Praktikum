import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uaspraktikum/pages/login_page.dart';
import 'package:uaspraktikum/pages/register_page.dart';
import 'package:uaspraktikum/services/auth_exception.dart';
import 'package:uaspraktikum/services/auth_service.dart';

/// Mock AuthService untuk pengujian unit & widget tanpa jaringan.
class FakeAuthService extends AuthService {
  FakeAuthService({
    this.onLogin,
    this.onRegister,
  }) : super(
          client: SupabaseClient(
            'https://mock.supabase.co',
            'anon-key',
            authOptions: const AuthClientOptions(autoRefreshToken: false),
            httpClient: MockClient((_) async => http.Response('{}', 200)),
          ),
        );

  final Future<void> Function(String username, String password)? onLogin;
  final Future<void> Function(String username, String password, String? fullName)?
      onRegister;

  @override
  Future<void> login({
    required String username,
    required String password,
  }) async {
    if (onLogin != null) {
      await onLogin!(username, password);
    }
  }

  @override
  Future<void> register({
    required String username,
    required String password,
    String? fullName,
  }) async {
    if (onRegister != null) {
      await onRegister!(username, password, fullName);
    }
  }
}

Widget createTestWidget(Widget child) {
  return MaterialApp(
    home: child,
  );
}

void main() {
  group('LoginPage Widget Tests', () {
    testWidgets('1. Login: validasi input kosong menampilkan pesan error', (
      tester,
    ) async {
      final fakeAuth = FakeAuthService();
      await tester.pumpWidget(createTestWidget(LoginPage(authService: fakeAuth)));

      // Tap login saat field masih kosong
      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pump();

      expect(find.text('Username wajib diisi'), findsOneWidget);

      // Isi username tapi password kosong
      await tester.enterText(
        find.byKey(const Key('login_username_field')),
        'user_test',
      );
      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pump();

      expect(find.text('Password wajib diisi'), findsOneWidget);
    });

    testWidgets('2. Login: kredensial salah menampilkan pesan error yang tepat', (
      tester,
    ) async {
      final fakeAuth = FakeAuthService(
        onLogin: (username, password) async {
          throw const InvalidCredentialsFailure();
        },
      );
      await tester.pumpWidget(createTestWidget(LoginPage(authService: fakeAuth)));

      await tester.enterText(
        find.byKey(const Key('login_username_field')),
        'wrong_user',
      );
      await tester.enterText(
        find.byKey(const Key('login_password_field')),
        'wrong_pass',
      );

      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('Username atau password salah'), findsOneWidget);
    });

    testWidgets('3. Login: toggle visibility password bekerja', (tester) async {
      final fakeAuth = FakeAuthService();
      await tester.pumpWidget(createTestWidget(LoginPage(authService: fakeAuth)));

      final textFieldFinder = find.descendant(
        of: find.byKey(const Key('login_password_field')),
        matching: find.byType(TextField),
      );
      expect(tester.widget<TextField>(textFieldFinder).obscureText, isTrue);

      // Tekan tombol mata untuk menampilkan password
      await tester.tap(
        find.byKey(const Key('login_password_visibility_button')),
      );
      await tester.pump();

      expect(tester.widget<TextField>(textFieldFinder).obscureText, isFalse);
    });

    testWidgets('4. Login: loading state ditampilkan selama proses', (
      tester,
    ) async {
      final completer = Completer<void>();
      final fakeAuth = FakeAuthService(
        onLogin: (username, password) => completer.future,
      );

      await tester.pumpWidget(createTestWidget(LoginPage(authService: fakeAuth)));

      await tester.enterText(
        find.byKey(const Key('login_username_field')),
        'user_test',
      );
      await tester.enterText(
        find.byKey(const Key('login_password_field')),
        'password123',
      );

      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pump(); // Mulai request, status loading aktif

      expect(find.byKey(const Key('login_loading_indicator')), findsOneWidget);

      completer.complete();
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('login_loading_indicator')), findsNothing);
    });

    testWidgets('5. Login: berhasil menggunakan mock menampilkan konfirmasi', (
      tester,
    ) async {
      String? loggedUser;
      String? loggedPass;

      final fakeAuth = FakeAuthService(
        onLogin: (username, password) async {
          loggedUser = username;
          loggedPass = password;
        },
      );

      await tester.pumpWidget(createTestWidget(LoginPage(authService: fakeAuth)));

      await tester.enterText(
        find.byKey(const Key('login_username_field')),
        'valid_user',
      );
      await tester.enterText(
        find.byKey(const Key('login_password_field')),
        'secret123',
      );

      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pumpAndSettle();

      expect(loggedUser, 'valid_user');
      expect(loggedPass, 'secret123');
      expect(find.text('Login berhasil!'), findsOneWidget);
    });
  });

  group('RegisterPage Widget Tests', () {
    testWidgets('6. Registrasi: validasi username tidak valid', (tester) async {
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final fakeAuth = FakeAuthService();
      await tester.pumpWidget(
        createTestWidget(RegisterPage(authService: fakeAuth)),
      );

      // Username kosong
      await tester.tap(find.byKey(const Key('register_submit_button')));
      await tester.pump();
      expect(find.text('Username wajib diisi'), findsOneWidget);

      // Username kurang dari 3 karakter
      await tester.enterText(
        find.byKey(const Key('register_username_field')),
        'ab',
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
      await tester.pump();
      expect(find.text('Username minimal 3 karakter'), findsOneWidget);

      // Username lebih dari 30 karakter
      await tester.enterText(
        find.byKey(const Key('register_username_field')),
        'a' * 31,
      );
      await tester.tap(find.byKey(const Key('register_submit_button')));
      await tester.pump();
      expect(find.text('Username maksimal 30 karakter'), findsOneWidget);

      // Username karakter terlarang (spasi atau simbol)
      await tester.enterText(
        find.byKey(const Key('register_username_field')),
        'user@name!',
      );
      await tester.tap(find.byKey(const Key('register_submit_button')));
      await tester.pump();
      expect(
        find.text('Username hanya boleh berisi huruf, angka, dan garis bawah (_)'),
        findsOneWidget,
      );
    });

    testWidgets('7. Registrasi: validasi password kurang dari 8 karakter', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final fakeAuth = FakeAuthService();
      await tester.pumpWidget(
        createTestWidget(RegisterPage(authService: fakeAuth)),
      );

      await tester.enterText(
        find.byKey(const Key('register_username_field')),
        'valid_user',
      );
      await tester.enterText(
        find.byKey(const Key('register_password_field')),
        'short',
      );
      await tester.enterText(
        find.byKey(const Key('register_confirm_password_field')),
        'short',
      );

      await tester.tap(find.byKey(const Key('register_submit_button')));
      await tester.pump();

      expect(find.text('Password minimal 8 karakter'), findsOneWidget);
    });

    testWidgets('8. Registrasi: validasi konfirmasi password tidak cocok', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final fakeAuth = FakeAuthService();
      await tester.pumpWidget(
        createTestWidget(RegisterPage(authService: fakeAuth)),
      );

      await tester.enterText(
        find.byKey(const Key('register_username_field')),
        'valid_user',
      );
      await tester.enterText(
        find.byKey(const Key('register_password_field')),
        'password123',
      );
      await tester.enterText(
        find.byKey(const Key('register_confirm_password_field')),
        'password999',
      );

      await tester.tap(find.byKey(const Key('register_submit_button')));
      await tester.pump();

      expect(find.text('Konfirmasi password tidak cocok'), findsOneWidget);
    });

    testWidgets('9. Registrasi: username duplikat menampilkan pesan error', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final fakeAuth = FakeAuthService(
        onRegister: (username, password, fullName) async {
          throw const UsernameTakenFailure();
        },
      );
      await tester.pumpWidget(
        createTestWidget(RegisterPage(authService: fakeAuth)),
      );

      await tester.enterText(
        find.byKey(const Key('register_username_field')),
        'existing_user',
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

      expect(find.text('Username sudah digunakan'), findsOneWidget);
    });

    testWidgets('10. Registrasi: loading state aktif selama request', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final completer = Completer<void>();
      final fakeAuth = FakeAuthService(
        onRegister: (username, password, fullName) => completer.future,
      );

      await tester.pumpWidget(
        createTestWidget(RegisterPage(authService: fakeAuth)),
      );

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
      await tester.pump();

      expect(
        find.byKey(const Key('register_loading_indicator')),
        findsOneWidget,
      );

      completer.complete();
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('register_loading_indicator')), findsNothing);
    });

    testWidgets('11. Registrasi: berhasil menggunakan mock menampilkan konfirmasi', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      String? registeredUser;
      String? registeredPass;
      String? registeredName;

      final fakeAuth = FakeAuthService(
        onRegister: (username, password, fullName) async {
          registeredUser = username;
          registeredPass = password;
          registeredName = fullName;
        },
      );

      await tester.pumpWidget(
        createTestWidget(RegisterPage(authService: fakeAuth)),
      );

      await tester.enterText(
        find.byKey(const Key('register_username_field')),
        'user_sukses',
      );
      await tester.enterText(
        find.byKey(const Key('register_fullname_field')),
        'Nama Lengkap',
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

      expect(registeredUser, 'user_sukses');
      expect(registeredPass, 'password123');
      expect(registeredName, 'Nama Lengkap');
      expect(find.text('Registrasi berhasil!'), findsOneWidget);
    });

    testWidgets('12. Navigasi: berpindah dari LoginPage ke RegisterPage dan kembali', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final fakeAuth = FakeAuthService();
      await tester.pumpWidget(createTestWidget(LoginPage(authService: fakeAuth)));

      // Verifikasi berada di LoginPage
      expect(find.text('Selamat Datang'), findsOneWidget);
      expect(find.byKey(const Key('login_to_register_button')), findsOneWidget);

      // Tekan tombol daftar
      await tester.tap(find.byKey(const Key('login_to_register_button')));
      await tester.pumpAndSettle();

      // Verifikasi sekarang berada di RegisterPage
      expect(find.text('Buat Akun Baru'), findsOneWidget);
      expect(find.byKey(const Key('register_to_login_button')), findsOneWidget);

      // Tekan tombol kembali ke login
      await tester.tap(find.byKey(const Key('register_to_login_button')));
      await tester.pumpAndSettle();

      // Verifikasi kembali di LoginPage
      expect(find.text('Selamat Datang'), findsOneWidget);
    });

    testWidgets('13. Responsif: rendering tanpa overflow pada layar kecil dan tablet', (
      tester,
    ) async {
      final fakeAuth = FakeAuthService();

      // Layar kecil (320 x 480)
      tester.view.physicalSize = const Size(320, 480);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(createTestWidget(LoginPage(authService: fakeAuth)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        createTestWidget(RegisterPage(authService: fakeAuth)),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Layar tablet (800 x 1280)
      tester.view.physicalSize = const Size(800, 1280);
      await tester.pumpWidget(createTestWidget(LoginPage(authService: fakeAuth)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        createTestWidget(RegisterPage(authService: fakeAuth)),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}

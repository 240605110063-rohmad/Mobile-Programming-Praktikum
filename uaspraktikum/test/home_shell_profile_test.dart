import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uaspraktikum/config/app_info.dart';
import 'package:uaspraktikum/pages/home_shell.dart';
import 'package:uaspraktikum/pages/information_page.dart';
import 'package:uaspraktikum/pages/prayer_page.dart';
import 'package:uaspraktikum/pages/profile_page.dart';
import 'package:uaspraktikum/services/auth_service.dart';

import 'support/test_doubles.dart';

const _testUserId = '11111111-2222-3333-4444-555555555555';

const _testUser = User(
  id: _testUserId,
  appMetadata: {},
  userMetadata: {},
  aud: 'authenticated',
  createdAt: '2026-01-01T00:00:00.000Z',
);

class _ProfileAccessAuthService extends AuthService {
  _ProfileAccessAuthService()
    : super(
        client: SupabaseClient(
          'https://mock.supabase.co',
          'anon-key',
          authOptions: const AuthClientOptions(autoRefreshToken: false),
          httpClient: MockClient((request) async {
            if (request.url.path.contains('/rest/v1/profiles')) {
              return http.Response(
                jsonEncode({
                  'id': _testUserId,
                  'username': 'uas_user',
                  'full_name': 'UAS User',
                  'created_at': '2026-04-05T09:30:00.000Z',
                }),
                200,
                request: request,
                headers: {'content-type': 'application/json'},
              );
            }
            return http.Response('{}', 200, request: request);
          }),
        ),
      );

  @override
  User? get currentUser => _testUser;
}

void _useLargeSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(900, 1200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

Widget _createHome(WidgetTester tester, AuthService authService) {
  final appState = createTestAppState();
  addTearDown(appState.dispose);
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
  });

  return MaterialApp(
    home: HomeShell(appState: appState, authService: authService),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('HomeShell - akses profil dari seluruh tab', () {
    testWidgets('1. Ikon profil muncul pada keempat tab utama tanpa duplikasi', (
      tester,
    ) async {
      _useLargeSurface(tester);
      final auth = _ProfileAccessAuthService();
      await tester.pumpWidget(_createHome(tester, auth));
      await tester.pumpAndSettle();

      final tabs = ['Cuaca', 'Jadwal Salat', 'Notifikasi', 'Informasi'];
      for (final tab in tabs) {
        await tester.tap(find.text(tab).last);
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('home_profile_button')),
          findsOneWidget,
          reason: 'Ikon profil harus tersedia di tab $tab',
        );
        expect(find.byType(AppBar), findsOneWidget);
      }

      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testWidgets('2. Menekan ikon profil membuka ProfilePage yang sudah ada', (
      tester,
    ) async {
      _useLargeSurface(tester);
      final auth = _ProfileAccessAuthService();
      await tester.pumpWidget(_createHome(tester, auth));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('home_profile_button')));
      await tester.pumpAndSettle();

      expect(find.byType(ProfilePage), findsOneWidget);
      expect(find.byKey(const Key('profile_card')), findsOneWidget);
      expect(find.text('@uas_user'), findsOneWidget);
      expect(find.text('UAS User'), findsWidgets);
      expect(find.byKey(const Key('profile_logout_button')), findsOneWidget);
    });

    testWidgets('3. Kembali dari profil mempertahankan tab dan state IndexedStack', (
      tester,
    ) async {
      _useLargeSurface(tester);
      final auth = _ProfileAccessAuthService();
      await tester.pumpWidget(_createHome(tester, auth));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Jadwal Salat').last);
      await tester.pumpAndSettle();
      expect(find.byType(PrayerPage), findsOneWidget);

      await tester.tap(find.byKey(const Key('home_profile_button')));
      await tester.pumpAndSettle();
      expect(find.byType(ProfilePage), findsOneWidget);

      await tester.tap(find.byKey(const Key('profile_back_button')));
      await tester.pumpAndSettle();

      expect(find.byType(ProfilePage), findsNothing);
      expect(find.byType(PrayerPage), findsOneWidget);

      final nav = tester.widget<NavigationBar>(
        find.byType(NavigationBar),
      );
      expect(nav.selectedIndex, 1);
    });

    testWidgets('4. Tab Informasi tidak lagi memuat kartu akses Profil Akun', (
      tester,
    ) async {
      _useLargeSurface(tester);
      final auth = _ProfileAccessAuthService();
      await tester.pumpWidget(_createHome(tester, auth));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Informasi').last);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('information_profile_access')), findsNothing);
      expect(find.byType(InformationPage), findsOneWidget);

      expect(find.text('Informasi Aplikasi'), findsOneWidget);
      expect(find.text('Panduan Penggunaan'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Tips Kesehatan Berdasarkan Cuaca'),
        300,
      );
      expect(find.text('Tips Kesehatan Berdasarkan Cuaca'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Pengembang'), 300);
      expect(find.text('Pengembang'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.textContaining(AppInfo.repository),
        300,
      );
      expect(find.textContaining(AppInfo.appName), findsWidgets);
      expect(find.textContaining('Versi:'), findsOneWidget);
      expect(find.textContaining(AppInfo.repository), findsOneWidget);
    });
  });
}

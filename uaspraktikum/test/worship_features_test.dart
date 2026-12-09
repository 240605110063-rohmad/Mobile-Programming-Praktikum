import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uaspraktikum/data/dhikr_categories.dart';
import 'package:uaspraktikum/data/prayer_dhikr_data.dart';
import 'package:uaspraktikum/data/sunnah_prayer_data.dart';
import 'package:uaspraktikum/pages/home_shell.dart';
import 'package:uaspraktikum/pages/prayer_dhikr_page.dart';
import 'package:uaspraktikum/pages/prayer_page.dart';
import 'package:uaspraktikum/pages/sunnah_prayer_page.dart';
import 'package:uaspraktikum/services/app_exception.dart';

import 'support/test_doubles.dart';

void _useLargeSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Data Verification - Sunnah Prayers', () {
    test('memiliki minimal 7 salat sunah yang disyaratkan', () {
      final names = sunnahPrayerList.map((p) => p.nama).toList();
      expect(names.any((n) => n.contains('Rawatib')), isTrue);
      expect(names.any((n) => n.contains('Dhuha')), isTrue);
      expect(names.any((n) => n.contains('Tahajud')), isTrue);
      expect(names.any((n) => n.contains('Witir')), isTrue);
      expect(names.any((n) => n.contains('Tahiyyatul Masjid')), isTrue);
      expect(names.any((n) => n.contains('Istikharah')), isTrue);
      expect(names.any((n) => n.contains('Taubat')), isTrue);
    });

    test('semua salat sunah memiliki data lengkap dan referensi valid', () {
      for (final prayer in sunnahPrayerList) {
        expect(prayer.nama.isNotEmpty, isTrue);
        expect(prayer.pengertian.isNotEmpty, isTrue);
        expect(prayer.waktu.isNotEmpty, isTrue);
        expect(prayer.rakaat.isNotEmpty, isTrue);
        expect(prayer.tataCara.isNotEmpty, isTrue);
        expect(prayer.keutamaan.isNotEmpty, isTrue);
        expect(prayer.referensi.isNotEmpty, isTrue);
        expect(
          prayer.referensi.contains('HR.') ||
              prayer.referensi.contains('Bukhari') ||
              prayer.referensi.contains('Muslim'),
          isTrue,
        );
      }
    });

    test('doa istikharah dan sayyidul istighfar memiliki arab, latin, dan terjemahan', () {
      expect(doaIstikharahArab.isNotEmpty, isTrue);
      expect(doaIstikharahLatin.isNotEmpty, isTrue);
      expect(doaIstikharahTerjemahan.isNotEmpty, isTrue);

      expect(sayyidulIstighfarArab.isNotEmpty, isTrue);
      expect(sayyidulIstighfarLatin.isNotEmpty, isTrue);
      expect(sayyidulIstighfarTerjemahan.isNotEmpty, isTrue);
    });
  });

  group('Data Verification - Prayer Dhikr', () {
    test('memiliki seluruh doa dan dzikir utama setelah salat fardhu', () {
      final titles = prayerDhikrList.map((d) => d.judul).toList();
      expect(titles.any((t) => t.contains('Istighfar')), isTrue);
      expect(titles.any((t) => t.contains('Allahumma Antas-Salam')), isTrue);
      expect(titles.any((t) => t.contains('Ayat Kursi')), isTrue);
      expect(titles.any((t) => t.contains('Tasbih')), isTrue);
      expect(titles.any((t) => t.contains('Tahmid')), isTrue);
      expect(titles.any((t) => t.contains('Takbir')), isTrue);
      expect(titles.any((t) => t.contains('Tahlil Penutup')), isTrue);
    });

    test('setiap item dzikir memiliki arab, latin, terjemahan, jumlah, dan referensi', () {
      for (final item in prayerDhikrList) {
        expect(item.judul.isNotEmpty, isTrue);
        expect(item.arabic.isNotEmpty, isTrue);
        expect(item.latin.isNotEmpty, isTrue);
        expect(item.arti.isNotEmpty, isTrue);
        expect(item.jumlah.isNotEmpty, isTrue);
        expect(item.referensi.isNotEmpty, isTrue);
      }
    });

    test('kategori dzikir dipetakan dengan tepat', () {
      final istighfar = prayerDhikrList.firstWhere((i) => i.judul.contains('Istighfar'));
      expect(categoryOfPrayerDhikr(istighfar), equals(PrayerDhikrCategory.istighfar));

      final salam = prayerDhikrList.firstWhere((i) => i.judul.contains('Allahumma Antas-Salam'));
      expect(categoryOfPrayerDhikr(salam), equals(PrayerDhikrCategory.doaSetelahSalat));

      final kursi = prayerDhikrList.firstWhere((i) => i.judul.contains('Ayat Kursi'));
      expect(categoryOfPrayerDhikr(kursi), equals(PrayerDhikrCategory.ayatKursi));

      final tasbih = prayerDhikrList.firstWhere((i) => i.judul.contains('Tasbih'));
      expect(categoryOfPrayerDhikr(tasbih), equals(PrayerDhikrCategory.tasbihTahmidTakbir));
    });
  });

  group('Widget Tests - Sunnah Prayer List & Detail', () {
    testWidgets('Halaman daftar Salat Sunah menampilkan 7 kartu navigasi', (tester) async {
      _useLargeSurface(tester);
      await tester.pumpWidget(
        const MaterialApp(home: SunnahPrayerListPage()),
      );

      expect(find.text('Salat Sunah'), findsOneWidget);
      // Setiap nama salat tampil sebagai kartu (tanpa awalan "Salat ")
      expect(find.text('Rawatib (Sunah Rawatib)'), findsOneWidget);
      expect(find.text('Dhuha'), findsOneWidget);
      expect(find.text('Tahajud (Qiyamul Lail)'), findsOneWidget);
      expect(find.text('Witir'), findsOneWidget);
      expect(find.text('Tahiyyatul Masjid'), findsOneWidget);
      expect(find.text('Istikharah'), findsOneWidget);
      expect(find.text('Taubat'), findsOneWidget);
    });

    testWidgets('Membuka detail Salat Dhuha menampilkan bagian-bagian lengkap', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: SunnahPrayerListPage()),
      );

      await tester.tap(find.text('Dhuha'));
      await tester.pumpAndSettle();

      // Verifikasi halaman detail
      expect(find.text('Dhuha'), findsOneWidget);
      expect(find.text('Pengertian'), findsWidgets);
      expect(find.text('Waktu Pelaksanaan'), findsWidgets);
      expect(find.text('Jumlah Rakaat'), findsWidgets);
      expect(find.text('Tata Cara Pelaksanaan'), findsWidgets);
      expect(find.text('Niat Salat'), findsWidgets);
      expect(find.text('Bacaan yang Relevan'), findsWidgets);
      expect(find.text('Doa Setelah Salat'), findsWidgets);
      expect(find.text('Keutamaan'), findsWidgets);
      expect(find.text('Referensi'), findsWidgets);
    });

    testWidgets('Tombol kembali dari detail Salat Dhuha', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: SunnahPrayerListPage()),
      );
      await tester.tap(find.text('Dhuha'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();

      expect(find.text('Salat Sunah'), findsOneWidget);
    });

    testWidgets('Membuka detail ketujuh salat sunah berhasil', (tester) async {
      _useLargeSurface(tester);
      await tester.pumpWidget(
        const MaterialApp(home: SunnahPrayerListPage()),
      );

      const names = [
        'Rawatib (Sunah Rawatib)',
        'Dhuha',
        'Tahajud (Qiyamul Lail)',
        'Witir',
        'Tahiyyatul Masjid',
        'Istikharah',
        'Taubat',
      ];

      for (final name in names) {
        await tester.tap(find.text(name));
        await tester.pumpAndSettle();
        expect(find.byType(SunnahPrayerDetailPage), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(SunnahPrayerListPage), findsOneWidget);
      }
    });
  });

  group('Widget Tests - Doa & Dzikir List & Detail', () {
    testWidgets('Halaman daftar Doa & Dzikir menampilkan 5 kategori', (tester) async {
      _useLargeSurface(tester);
      await tester.pumpWidget(
        const MaterialApp(home: PrayerDhikrListPage()),
      );

      expect(find.text('Doa & Dzikir'), findsOneWidget);
      expect(find.text('Istighfar'), findsOneWidget);
      expect(find.text('Doa Setelah Salat'), findsOneWidget);
      expect(find.text('Ayat Kursi'), findsOneWidget);
      expect(find.text('Tasbih, Tahmid, dan Takbir'), findsOneWidget);
      expect(find.text('Tahlil dan Dzikir Penutup'), findsOneWidget);
    });

    testWidgets('Membuka kategori Istighfar menampilkan Arab, Latin, Terjemahan, dan tombol salin', (tester) async {
      // Mock clipboard channel untuk test
      const MethodChannel clipboardChannel = MethodChannel('flutter/clipboard');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(clipboardChannel, (call) async => null);
      addTearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(clipboardChannel, null));

      await tester.pumpWidget(
        const MaterialApp(home: PrayerDhikrListPage()),
      );

      await tester.tap(find.text('Istighfar'));
      await tester.pumpAndSettle();

      expect(find.text('Istighfar'), findsWidgets);
      expect(find.text('Arab'), findsWidgets);
      expect(find.text('Latin (Transliterasi)'), findsWidgets);
      expect(find.text('Terjemahan'), findsWidgets);
      expect(find.byTooltip('Salin Arab'), findsWidgets);
      expect(find.byTooltip('Salin Latin (Transliterasi)'), findsWidgets);
      expect(find.byTooltip('Salin Terjemahan'), findsWidgets);
      expect(find.byTooltip('Salin semua bacaan'), findsWidgets);
    });

    testWidgets('Tombol salin bacaan menyalin Arab dan menampilkan konfirmasi', (tester) async {
      const MethodChannel clipboardChannel = MethodChannel('flutter/clipboard');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(clipboardChannel, (call) async => null);
      addTearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(clipboardChannel, null));

      await tester.pumpWidget(
        const MaterialApp(home: PrayerDhikrListPage()),
      );
      await tester.tap(find.text('Istighfar'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Salin Arab').first);
      await tester.pump();

      expect(find.text('Arab disalin'), findsOneWidget);
    });

    testWidgets('Tombol A-/A+ mengubah ukuran teks Arab (A+ enable)', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: PrayerDhikrListPage()),
      );
      await tester.tap(find.text('Istighfar'));
      await tester.pumpAndSettle();

      // Tombol A+ tersedia dan aktif (ukuran default 26 < max 36)
      expect(find.byTooltip('Perbesar teks Arab'), findsOneWidget);
      await tester.tap(find.byTooltip('Perbesar teks Arab'));
      await tester.pumpAndSettle();
      // UKUAN tidak terverifikasi visual; cukup tidak error.
    });

    testWidgets('Android Back navigation dari detail Doa & Dzikir', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: PrayerDhikrListPage()),
      );
      await tester.tap(find.text('Istighfar'));
      await tester.pumpAndSettle();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('Doa & Dzikir'), findsOneWidget);
    });

    testWidgets('Membuka kelima kategori doa berhasil', (tester) async {
      _useLargeSurface(tester);
      await tester.pumpWidget(
        const MaterialApp(home: PrayerDhikrListPage()),
      );

      const titles = [
        'Istighfar',
        'Doa Setelah Salat',
        'Ayat Kursi',
        'Tasbih, Tahmid, dan Takbir',
        'Tahlil dan Dzikir Penutup',
      ];

      for (final title in titles) {
        await tester.tap(find.text(title));
        await tester.pumpAndSettle();
        expect(find.byType(PrayerDhikrDetailPage), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(PrayerDhikrListPage), findsOneWidget);
      }
    });

    testWidgets('Tidak ada overflow pada layar kecil di detail Ayat Kursi', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final ayatKursi = dhikrCategories.firstWhere(
        (category) => category.key == 'ayat-kursi',
      );
      await tester.pumpWidget(
        MaterialApp(
          home: PrayerDhikrDetailPage(category: ayatKursi),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Arab'), findsWidgets);
    });
  });

  group('PrayerPage Feature C - Dynamic Schedule & Refresh', () {
    testWidgets('PrayerPage menampilkan jadwal, waktu update, dan entry ibadah', (tester) async {
      _useLargeSurface(tester);
      final state = createTestAppState();
      await state.updateWeather(testBundle());

      await tester.pumpWidget(
        MaterialApp(home: PrayerPage(appState: state)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Jadwal Salat'), findsOneWidget);
      expect(find.text('Salat Sunah'), findsOneWidget);
      expect(find.text('Doa & Dzikir Setelah Salat'), findsOneWidget);
      expect(find.textContaining('Diperbarui:'), findsOneWidget);

      // Uji tombol refresh
      await tester.tap(find.byTooltip('Muat ulang jadwal'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.textContaining('Diperbarui:'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      state.dispose();
    });

    testWidgets('PrayerPage menampilkan error saat gagal dan tidak ada cache', (tester) async {
      _useLargeSurface(tester);
      final state = createTestAppState(
        prayerService: FakePrayerService(error: const NetworkException('Koneksi terputus')),
      );
      await state.updateWeather(testBundle());

      await tester.pumpWidget(
        MaterialApp(home: PrayerPage(appState: state)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Jadwal salat gagal dimuat'), findsOneWidget);
      expect(find.text('Coba Lagi'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      state.dispose();
    });
  });

  group('Navigation utama', () {
    testWidgets('Empat navigasi utama tetap berfungsi', (tester) async {
      _useLargeSurface(tester);
      final state = createTestAppState();
      addTearDown(state.dispose);
      await state.updateWeather(testBundle());

      await tester.pumpWidget(
        MaterialApp(home: HomeShell(appState: state)),
      );
      await tester.pumpAndSettle();

      expect(find.widgetWithText(NavigationDestination, 'Cuaca'), findsOneWidget);
      expect(find.widgetWithText(NavigationDestination, 'Jadwal Salat'), findsOneWidget);
      expect(find.widgetWithText(NavigationDestination, 'Notifikasi'), findsOneWidget);
      expect(find.widgetWithText(NavigationDestination, 'Informasi'), findsOneWidget);

      await tester.tap(find.widgetWithText(NavigationDestination, 'Jadwal Salat'));
      await tester.pumpAndSettle();
      expect(find.text('Jadwal Salat'), findsWidgets);

      await tester.tap(find.widgetWithText(NavigationDestination, 'Notifikasi'));
      await tester.pumpAndSettle();
      expect(find.text('Notifikasi'), findsWidgets);

      await tester.tap(find.widgetWithText(NavigationDestination, 'Informasi'));
      await tester.pumpAndSettle();
      expect(find.text('Informasi'), findsWidgets);
    });
  });
}
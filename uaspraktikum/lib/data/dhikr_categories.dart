import 'package:flutter/material.dart';
import '../models/dhikr_category.dart';
import '../models/prayer_dhikr.dart';
import 'prayer_dhikr_data.dart';

/// Lima kategori halaman Doa & Dzikir.
/// Semua item dari [prayerDhikrList] tetap tampil, termasuk item "Lainnya"
/// yang digabungkan sebagai doa/dzikir tambahan pada kategori kelima.
List<DhikrCategoryInfo> get dhikrCategories {
  List<PrayerDhikrItem> byCategory(PrayerDhikrCategory category) =>
      prayerDhikrList.where((item) => categoryOfPrayerDhikr(item) == category).toList();

  final additional = byCategory(PrayerDhikrCategory.lainya);

  return [
    DhikrCategoryInfo(
      key: 'istighfar',
      title: 'Istighfar',
      description: 'Bacaan permohonan ampunan setelah salat.',
      icon: Icons.healing,
      items: byCategory(PrayerDhikrCategory.istighfar),
    ),
    DhikrCategoryInfo(
      key: 'doa-setelah-salat',
      title: 'Doa Setelah Salat',
      description: 'Doa yang diriwayatkan dari Nabi ﷺ setelah salam.',
      icon: Icons.menu_book,
      items: byCategory(PrayerDhikrCategory.doaSetelahSalat),
    ),
    DhikrCategoryInfo(
      key: 'ayat-kursi',
      title: 'Ayat Kursi',
      description: 'Ayat Agung dari QS. Al-Baqarah 2:255 beserta keutamaannya.',
      icon: Icons.auto_stories,
      items: byCategory(PrayerDhikrCategory.ayatKursi),
    ),
    DhikrCategoryInfo(
      key: 'tasbih-tahmid-takbir',
      title: 'Tasbih, Tahmid, dan Takbir',
      description: 'Dzikir 33/34 kali beserta penjelasan perbedaan riwayatnya.',
      icon: Icons.repeat,
      items: byCategory(PrayerDhikrCategory.tasbihTahmidTakbir),
    ),
    DhikrCategoryInfo(
      key: 'tahlil-penutup',
      title: 'Tahlil dan Dzikir Penutup',
      description: 'Penutup rangkaian dzikir, plus doa dan dzikir tambahan.',
      icon: Icons.check_circle_outline,
      items: [
        ...byCategory(PrayerDhikrCategory.tahlil),
        ...additional,
      ],
    ),
  ];
}

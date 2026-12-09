import 'package:flutter/material.dart';
import 'prayer_dhikr.dart';

/// Kategori halaman Doa & Dzikir yang dipakai untuk daftar dan detail.
class DhikrCategoryInfo {
  const DhikrCategoryInfo({
    required this.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.items,
  });

  final String key;
  final String title;
  final String description;
  final IconData icon;
  final List<PrayerDhikrItem> items;
}

import 'package:flutter/material.dart';

/// Token warna khusus halaman Salat Sunah dan Doa & Dzikir.
/// Dipakai agar kartu terang sangat kontras terhadap gradient biru aplikasi.
const Color worshipSurface = Color(0xFFF4F8FC);
const Color worshipSurfaceStrong = Color(0xFFFFFFFF);
const Color worshipBorder = Color(0xFFD5E2EF);
const Color worshipText = Color(0xFF19324A);
const Color worshipSecondaryText = Color(0xFF52677D);
const Color worshipAccent = Color(0xFF0D47A1);
const Color worshipDisabled = Color(0xFFE0E6EC);

BoxDecoration worshipCardDecoration({double radius = 16}) {
  return BoxDecoration(
    color: worshipSurfaceStrong,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: worshipBorder),
    boxShadow: [
      BoxShadow(
        color: const Color(0xFF19324A).withValues(alpha: 0.08),
        blurRadius: 10,
        offset: const Offset(0, 4),
      ),
    ],
  );
}

BoxDecoration worshipNestedDecoration() {
  return BoxDecoration(
    color: worshipSurface,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: worshipBorder),
  );
}

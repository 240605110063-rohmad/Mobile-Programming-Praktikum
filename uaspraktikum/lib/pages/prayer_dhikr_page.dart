import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/dhikr_category.dart';
import '../models/prayer_dhikr.dart';
import '../ui/worship_style.dart';
import '../widgets/prayer_dhikr_section.dart';

/// Halaman daftar kategori Doa & Dzikir, subhalaman dari Jadwal Salat.
class PrayerDhikrListPage extends StatelessWidget {
  const PrayerDhikrListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: worshipSurface,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: worshipAccent,
        foregroundColor: Colors.white,
        title: const Text('Doa & Dzikir'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Kembali',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Text(
                'Pilih kategori untuk melihat Arab, Latin, terjemahan, jumlah, dan referensinya.',
                style: TextStyle(
                  color: worshipSecondaryText,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ),
            Expanded(
              child: PrayerDhikrSection(
                onCategorySelected: (category) {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          PrayerDhikrDetailPage(category: category),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Halaman detail satu kategori Doa & Dzikir.
class PrayerDhikrDetailPage extends StatefulWidget {
  const PrayerDhikrDetailPage({super.key, required this.category});

  final DhikrCategoryInfo category;

  @override
  State<PrayerDhikrDetailPage> createState() => _PrayerDhikrDetailPageState();
}

class _PrayerDhikrDetailPageState extends State<PrayerDhikrDetailPage> {
  double _arabicFontSize = 26;

  static const double _minFont = 20;
  static const double _maxFont = 36;

  @override
  Widget build(BuildContext context) {
    final category = widget.category;
    final items = category.items;
    final additionalStart =
        category.key == 'tahlil-penutup' ? items.length - 2 : -1;

    return Scaffold(
      backgroundColor: worshipSurface,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: worshipAccent,
        foregroundColor: Colors.white,
        title: Text(category.title, overflow: TextOverflow.ellipsis),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Kembali',
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          _fontButton(
            label: 'A-',
            tooltip: 'Kecilkan teks Arab',
            enabled: _arabicFontSize > _minFont,
            onPressed: () => setState(() => _arabicFontSize -= 2),
          ),
          const SizedBox(width: 4),
          _fontButton(
            label: 'A+',
            tooltip: 'Perbesar teks Arab',
            enabled: _arabicFontSize < _maxFont,
            onPressed: () => setState(() => _arabicFontSize += 2),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: worshipAccent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  category.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                category.description,
                style: const TextStyle(
                  color: worshipSecondaryText,
                  fontSize: 13,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 16),
              for (var i = 0; i < items.length; i++) ...[
                if (i == additionalStart) ...[
                  const SizedBox(height: 4),
                  _buildSectionTitle('Dzikir & Doa Tambahan'),
                ],
                _buildItemCard(items[i]),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _fontButton({
    required String label,
    required String tooltip,
    required bool enabled,
    required VoidCallback onPressed,
  }) {
    return Tooltip(
      message: tooltip,
      child: TextButton(
        onPressed: enabled ? onPressed : null,
        style: TextButton.styleFrom(
          minimumSize: const Size(40, 40),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          backgroundColor: enabled ? worshipAccent : worshipDisabled,
          foregroundColor: enabled ? Colors.white : worshipSecondaryText,
          disabledBackgroundColor: worshipDisabled,
          disabledForegroundColor: worshipSecondaryText,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 8, 2, 10),
      child: Text(
        title,
        style: const TextStyle(
          color: worshipText,
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildItemCard(PrayerDhikrItem item) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: worshipCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  item.judul,
                  style: const TextStyle(
                    color: worshipText,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    height: 1.35,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.copy_all, size: 20, color: worshipAccent),
                tooltip: 'Salin semua bacaan',
                onPressed: () => _copy(
                  [
                    item.arabic,
                    item.latin,
                    item.arti,
                  ].join('\n\n'),
                  'Semua bacaan disalin',
                ),
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(width: 36, height: 36),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildTextSection(
            label: 'Arab',
            text: item.arabic,
            copyText: item.arabic,
            textDirection: TextDirection.rtl,
            fontSize: _arabicFontSize,
            height: 1.9,
          ),
          const SizedBox(height: 8),
          _buildTextSection(
            label: 'Latin (Transliterasi)',
            text: item.latin,
            copyText: item.latin,
            fontSize: 14,
          ),
          const SizedBox(height: 8),
          _buildTextSection(
            label: 'Terjemahan',
            text: item.arti,
            copyText: item.arti,
            fontSize: 13,
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: worshipNestedDecoration(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildMetaRow(Icons.format_list_numbered, 'Jumlah', item.jumlah),
                const SizedBox(height: 6),
                _buildMetaRow(
                  Icons.menu_book,
                  'Referensi',
                  item.referensi,
                  isReference: true,
                ),
                if (item.catatan != null && item.catatan!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  _buildMetaRow(Icons.info_outline, 'Catatan', item.catatan!),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetaRow(
    IconData icon,
    String label,
    String value, {
    bool isReference = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 14,
          color: isReference ? worshipAccent : worshipSecondaryText,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            '$label: $value',
            style: TextStyle(
              color: isReference ? worshipAccent : worshipSecondaryText,
              fontSize: 11,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextSection({
    required String label,
    required String text,
    required String copyText,
    TextDirection? textDirection,
    required double fontSize,
    double height = 1.6,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: worshipNestedDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: worshipAccent,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.copy, size: 17, color: worshipAccent),
                tooltip: 'Salin $label',
                onPressed: () => _copy(copyText, '$label disalin'),
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(width: 36, height: 36),
              ),
            ],
          ),
          SelectableText(
            text,
            textDirection: textDirection,
            style: TextStyle(
              color: worshipText,
              fontSize: fontSize,
              height: height,
            ),
          ),
        ],
      ),
    );
  }

  void _copy(String text, String message) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: worshipAccent,
      ),
    );
  }
}

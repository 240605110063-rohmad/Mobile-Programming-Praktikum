import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/sunnah_prayer_data.dart';
import '../models/sunnah_prayer.dart';
import '../ui/worship_style.dart';
import '../widgets/sunnah_prayer_section.dart';

/// Halaman daftar Salat Sunah, subhalaman dari Jadwal Salat.
class SunnahPrayerListPage extends StatelessWidget {
  const SunnahPrayerListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: worshipSurface,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: worshipAccent,
        foregroundColor: Colors.white,
        title: const Text('Salat Sunah'),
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
                'Pilih salat sunah untuk melihat pengertian, waktu, rakaat, tata cara, dan referensinya.',
                style: TextStyle(
                  color: worshipSecondaryText,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ),
            Expanded(
              child: SunnahPrayerSection(
                onPrayerSelected: (prayer) {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => SunnahPrayerDetailPage(prayer: prayer),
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

/// Halaman detail satu salat sunah.
class SunnahPrayerDetailPage extends StatelessWidget {
  const SunnahPrayerDetailPage({super.key, required this.prayer});

  final SunnahPrayer prayer;

  @override
  Widget build(BuildContext context) {
    final related = _relatedRecitation(prayer.nama);

    return Scaffold(
      backgroundColor: worshipSurface,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: worshipAccent,
        foregroundColor: Colors.white,
        title: Text(
          _shortName(prayer.nama),
          overflow: TextOverflow.ellipsis,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Kembali',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTitleCard(),
              const SizedBox(height: 12),
              _buildInfoCard('Pengertian', prayer.pengertian),
              _buildInfoCard('Waktu Pelaksanaan', prayer.waktu),
              _buildInfoCard('Jumlah Rakaat', prayer.rakaat),
              _buildInfoCard('Tata Cara Pelaksanaan', prayer.tataCara),
              _buildInfoCard('Niat Salat', _niat(prayer)),
              const SizedBox(height: 4),
              _buildSectionTitle('Bacaan yang Relevan'),
              if (related == null)
                _buildInfoCard(
                  'Bacaan',
                  'Tidak ada bacaan khusus yang tercantum dalam materi ini.',
                )
              else
                _buildRecitationCard(context, related),
              const SizedBox(height: 4),
              _buildSectionTitle('Doa Setelah Salat'),
              _buildInfoCard(
                'Keterangan',
                _doaAfterPrayerNote(prayer.nama, related),
              ),
              _buildInfoCard('Keutamaan', prayer.keutamaan),
              _buildInfoCard('Referensi', prayer.referensi, isReference: true),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTitleCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: worshipCardDecoration(radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.mosque_outlined, color: worshipAccent, size: 28),
          const SizedBox(height: 10),
          Text(
            prayer.nama,
            style: const TextStyle(
              color: worshipText,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Detail salat sunah',
            style: const TextStyle(
              color: worshipSecondaryText,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 12, 2, 8),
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

  Widget _buildInfoCard(
    String label,
    String value, {
    bool isReference = false,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: worshipCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: isReference ? worshipAccent : worshipSecondaryText,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: isReference ? worshipAccent : worshipText,
              fontSize: 14,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecitationCard(BuildContext context, _RelatedRecitation related) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: worshipCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            related.label,
            style: const TextStyle(
              color: worshipText,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          _buildCopyableText(
            context: context,
            label: 'Arab',
            text: related.arabic,
            copyText: related.arabic,
            textDirection: TextDirection.rtl,
            fontSize: 24,
            height: 1.9,
          ),
          const SizedBox(height: 8),
          _buildCopyableText(
            context: context,
            label: 'Latin',
            text: related.latin,
            copyText: related.latin,
            fontSize: 14,
          ),
          const SizedBox(height: 8),
          _buildCopyableText(
            context: context,
            label: 'Terjemahan',
            text: related.arti,
            copyText: related.arti,
            fontSize: 13,
          ),
          const SizedBox(height: 10),
          Text(
            'Sumber: ${related.source}',
            style: const TextStyle(
              color: worshipSecondaryText,
              fontSize: 11,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCopyableText({
    required BuildContext context,
    required String label,
    required String text,
    required String copyText,
    TextDirection? textDirection,
    double fontSize = 14,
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
                icon: const Icon(Icons.copy, size: 18, color: worshipAccent),
                tooltip: 'Salin $label',
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(width: 36, height: 36),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: copyText));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('$label disalin'),
                      behavior: SnackBarBehavior.floating,
                      backgroundColor: worshipAccent,
                    ),
                  );
                },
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

  String _shortName(String nama) =>
      nama.startsWith('Salat ') ? nama.substring(6) : nama;

  String _niat(SunnahPrayer prayer) {
    for (final line in prayer.tataCara.split('\n')) {
      if (line.contains('Niati')) return line.trim();
    }
    return 'Niat mengikuti bacaan yang tercantum pada tata cara. Tidak ditambahkan niat di luar sumber.';
  }

  _RelatedRecitation? _relatedRecitation(String nama) {
    if (nama.contains('Istikharah')) {
      return _RelatedRecitation(
        label: 'Doa Istikharah',
        arabic: doaIstikharahArab,
        latin: doaIstikharahLatin,
        arti: doaIstikharahTerjemahan,
        source: 'HR. Bukhari 7390, HR. Tirmidzi 480, Hisnul Muslim 141.',
      );
    }
    if (nama.contains('Taubat')) {
      return _RelatedRecitation(
        label: 'Sayyidul Istighfar',
        arabic: sayyidulIstighfarArab,
        latin: sayyidulIstighfarLatin,
        arti: sayyidulIstighfarTerjemahan,
        source: 'HR. Bukhari 6306, Hisnul Muslim 20.',
      );
    }
    return null;
  }

  String _doaAfterPrayerNote(String nama, _RelatedRecitation? related) {
    if (related == null) {
      return 'Tidak ada doa khusus yang tercantum dalam materi salat ini. '
          'Bacaan dzikir umum setelah salat tersedia pada menu Doa & Dzikir.';
    }
    if (nama.contains('Istikharah')) {
      return 'Doa istikharah dibaca setelah salat 2 rakaat. Sumber: ${related.source}';
    }
    return 'Sayyidul Istighfar dianjurkan dibaca saat bertaubat, termasuk setelah salat taubat. Sumber: ${related.source}';
  }
}

class _RelatedRecitation {
  const _RelatedRecitation({
    required this.label,
    required this.arabic,
    required this.latin,
    required this.arti,
    required this.source,
  });

  final String label;
  final String arabic;
  final String latin;
  final String arti;
  final String source;
}

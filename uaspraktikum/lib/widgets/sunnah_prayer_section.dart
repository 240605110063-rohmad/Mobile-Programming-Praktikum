import 'package:flutter/material.dart';
import '../data/sunnah_prayer_data.dart';
import '../models/sunnah_prayer.dart';
import '../ui/worship_style.dart';

/// Daftar Salat Sunah berbentuk kartu navigasi (bukan accordion).
class SunnahPrayerSection extends StatelessWidget {
  const SunnahPrayerSection({
    super.key,
    required this.onPrayerSelected,
  });

  final ValueChanged<SunnahPrayer> onPrayerSelected;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: sunnahPrayerList.length,
      itemBuilder: (context, index) {
        final prayer = sunnahPrayerList[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => onPrayerSelected(prayer),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: worshipCardDecoration(),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: worshipAccent.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.mosque_outlined,
                        color: worshipAccent,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _shortName(prayer.nama),
                            style: const TextStyle(
                              color: worshipText,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _shortDescription(prayer),
                            style: const TextStyle(
                              color: worshipSecondaryText,
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.schedule,
                                size: 14,
                                color: worshipAccent,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  _shortTime(prayer.nama),
                                  style: const TextStyle(
                                    color: worshipSecondaryText,
                                    fontSize: 12,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                        color: worshipAccent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  String _shortName(String nama) {
    if (nama.startsWith('Salat ')) return nama.substring(6);
    return nama;
  }

  String _shortDescription(SunnahPrayer prayer) {
    final text = prayer.pengertian.trim();
    final dot = text.indexOf('. ');
    final first = dot >= 0 ? text.substring(0, dot + 1) : text;
    return first.length > 110 ? '${first.substring(0, 107)}...' : first;
  }

  String _shortTime(String nama) {
    if (nama.contains('Rawatib')) return 'Beriringan dengan salat fardhu lima waktu';
    if (nama.contains('Dhuha')) return 'Setelah matahari naik hingga sebelum Zuhur';
    if (nama.contains('Tahajud')) return 'Malam, setelah Isya hingga sebelum Subuh';
    if (nama.contains('Witir')) return 'Setelah Isya hingga sebelum Subuh';
    if (nama.contains('Tahiyyatul Masjid')) return 'Saat masuk masjid, sebelum duduk';
    if (nama.contains('Istikharah')) return 'Kapan saja di luar waktu larangan salat';
    if (nama.contains('Taubat')) return 'Kapan saja di luar waktu larangan salat';
    return 'Lihat detail untuk waktu pelaksanaan';
  }
}

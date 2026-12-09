/// Model item doa/dzikir setelah salat fardhu.
class PrayerDhikrItem {
  const PrayerDhikrItem({
    required this.judul,
    required this.arabic,
    required this.latin,
    required this.arti,
    required this.jumlah,
    required this.referensi,
    this.catatan,
  });

  final String judul;
  final String arabic;
  final String latin;
  final String arti;
  final String jumlah;
  final String referensi;
  final String? catatan;
}
/// Model data salat sunah dengan informasi lengkap dan referensi.
class SunnahPrayer {
  const SunnahPrayer({
    required this.nama,
    required this.pengertian,
    required this.waktu,
    required this.rakaat,
    required this.tataCara,
    required this.keutamaan,
    required this.referensi,
  });

  final String nama;
  final String pengertian;
  final String waktu;
  final String rakaat;
  final String tataCara;
  final String keutamaan;
  final String referensi;
}

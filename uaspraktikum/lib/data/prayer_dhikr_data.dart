import '../models/prayer_dhikr.dart';

/// Daftar doa dan dzikir setelah salat fardhu.
/// Semua teks Arab, transliterasi (latin), dan terjemahan diambil dari kitab hadis sahih
/// (Shahih Bukhari, Shahih Muslim, Sunan Abu Dawud, Sunan an-Nasa'i, Sunan Tirmidzi, Sunan Ibn Majah,
/// Riyadhus Shalihin, Hisnul Muslim, Kemenag RI Al-Qur'an dan Terjemahannya).
/// Jika terdapat beberapa riwayat/perbedaan, disebutkan di catatan.
const List<PrayerDhikrItem> prayerDhikrList = [
  // A. Istighfar
  PrayerDhikrItem(
    judul: 'Istighfar (Memohon Ampunan)',
    arabic: 'أَسْتَغْفِرُ اللَّهَ',
    latin: 'Astaghfirullāh',
    arti: 'Aku memohon ampun kepada Allah.',
    jumlah: '3 kali (setelah salam, sebelum dzikir lain) — berdasarkan HR. Muslim 591 (Thauban: Nabi salam lalu istighfar 3x). Beberapa ulama menganjurkan sampai 70x atau 100x.',
    referensi: 'HR. Muslim 591, HR. Tirmidzi 3410, Hisnul Muslim 66, Riyadhus Shalihin 1415, 1876.',
    catatan: 'Dalam HR. Muslim 591, Nabi ﷺ setelah salam membaca "Astaghfirullah" 3 kali baru doa "Allahumma antas-salam...". Istighfar boleh dibaca kapan saja.',
  ),

  // B. Doa Setelah Salat (Allahumma antas-salam)
  PrayerDhikrItem(
    judul: 'Doa "Allahumma Antas-Salam"',
    arabic: 'اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ',
    latin: 'Allāhumma anta as-salāmu wa minka as-salām, tabārakta yā dhā al-jalāli wal-ikrām',
    arti:
        'Ya Allah, Engkau Maha Sejahtera (Sumber Kesejahteraan) dan dari-Mu lah kesejahteraan. '
        'Maha Berkah Engkau, wahai Pemilik keagungan dan kemuliaan.',
    jumlah: '1 kali (setelah istighfar 3x) — HR. Muslim 591, 592, HR. Bukhari 6328, Hisnul Muslim 66.',
    referensi:
        'HR. Muslim 591 (Thauban), 592 (\'Aisyah), HR. Bukhari 6328, Sunan an-Nasa\'i 1337, 1338, '
        'Sunan Abi Dawud 1512, Tirmidzi 298, Ibn Majah 924, 928, Hisnul Muslim 66, Riyadhus Shalihin 1415, 1876.',
    catatan: 'Riwayat Thauban (Muslim 591): setelah salam, istighfar 3x, baru doa ini. '
        'Riwayat \'Aisyah (Muslim 592): Nabi ﷺ duduk secukupnya membaca doa ini saja. '
        'Keduanya sahih; praktik menggabungkan (istighfar 3x + doa ini) adalah yang paling lengkap.',
  ),

  // C. Doa Memohon Pertolongan Berdzikir, Bersyukur, Beribadah
  PrayerDhikrItem(
    judul: 'Doa Memohon Pertolongan Berdzikir, Bersyukur, dan Beribadah',
    arabic: 'اللَّهُمَّ أَعِنِّي عَلَى ذِكْرِكَ وَشُكْرِكَ وَحُسْنِ عِبَادَتِكَ',
    latin: 'Allāhumma a\'innī \'alā dzikrika wa syukrika wa ḥusni \'ibādatik',
    arti:
        'Ya Allah, bantulah aku untuk berdzikir kepada-Mu, bersyukur kepada-Mu, dan beribadah kepada-Mu dengan sebaik-baiknya.',
    jumlah: '1 kali (setiap selesai salat fardhu) — HR. Abu Dawud 1522, Sunan an-Nasa\'i 1303, Riyadhus Shalihin 384, 1422.',
    referensi:
        'HR. Abu Dawud 1522 (Mu\'adz bin Jabal), Sunan an-Nasa\'i 1303, '
        'Tirmidzi (dalam Mishkat 949), Musnad Ahmad, Riyadhus Shalihin 384, 1422, Hisnul Muslim 59.',
    catatan: 'Nabi ﷺ berkata kepada Mu\'adz: "Wahai Mu\'adz, aku mencintaimu, maka jangan sekali-kali engkau tinggalkan membaca doa ini di akhir setiap salat." (HR. Abu Dawud 1522 - shahih).',
  ),

  // D. Ayat Kursi (QS. Al-Baqarah 2:255)
  PrayerDhikrItem(
    judul: 'Ayat Kursi (Al-Baqarah 2:255)',
    arabic: 'ٱللَّهُ لَآ إِلَٰهَ إِلَّا هُوَ ٱلْحَىُّ ٱلْقَيُّومُ ۚ لَا تَأْخُذُهُۥ سِنَةٌۭ وَلَا نَوْمٌۭ ۚ لَّهُۥ مَا فِى ٱلسَّمَٰوَٰتِ وَمَا فِى ٱلْأَرْضِ ۗ مَن ذَا ٱلَّذِى يَشْفَعُ عِندَهُۥٓ إِلَّا بِإِذْنِهِۦ ۚ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ وَلَا يُحِيطُونَ بِشَىْءٍۢ مِّنْ عِلْمِهِۦٓ إِلَّا بِمَا شَآءَ ۚ وَسِعَ كُرْسِيُّهُ ٱلسَّمَٰوَٰتِ وَٱلْأَرْضَ ۖ وَلَا يَـُٔودُهُۥ حِفْظُهُمَا ۚ وَهُوَ ٱلْعَلِىُّ ٱلْعَظِيمُ',
    latin:
        'Allāhu lā ilāha illā Huwa, al-Ḥayyul-Qayyūm. Lā ta\'khuzuhu sinatun wa lā nawm. Lahū mā fī as-samāwāti wa mā fī al-arḍ. Man dhā alladhī yasyfa\'u \'indahū illā bi\'iznihī. Ya\'lamu mā bayna aydīhim wa mā khalfahum, wa lā yuḥīṭūna bisyay\'in min \'ilmihī illā bimā syā\'a. Wasi\'a kursiyuhu as-samāwāti wa al-arḍ, wa lā ya\'ūduhu ḥifẓuhumā, wa Huwa al-\'Aliyyul-\'Aẓīm.',
    arti:
        'Allah, tidak ada Tuhan (yang berhak disembah) melainkan Dia, Yang Hidup kekal lagi terus-menerus mengurus (makhluk-Nya); tidak mengantuk dan tidak tidur. Kepunyaan-Nya apa yang di langit dan di bumi. Tiada yang dapat memberi syafa\'at di sisi Allah tanpa izin-Nya. Allah mengetahui apa-apa yang di hadapan mereka dan di belakang mereka, dan mereka tidak mengetahui apa-apa dari ilmu Allah melainkan apa yang dikehendaki-Nya. Kursi Allah meliputi langit dan bumi. Dan Allah tidak merasa berat memelihara keduanya, dan Allah Maha Tinggi lagi Maha Besar.',
    jumlah: '1 kali (setelah salat fardhu) — HR. Nasa\'i 10091, Tirmidzi 2858, Hisnul Muslim 68.',
    referensi:
        'Al-Qur\'an Surah Al-Baqarah 2:255 (Kemenag RI). '
        'Hadits keutamaan: "Barangsiapa membaca Ayat Kursi di dubur setiap salat fardhu, tidak ada halangan baginya memasuki surga kecuali mati." (HR. Nasa\'i 10091, Tirmidzi 2858 - hasan). '
        'HR. Tirmidzi: "Ayat Kursi pemimpin ayat Al-Qur\'an."',
    catatan: 'Teks Arab dan terjemahan mengikuti Mushaf Al-Qur\'an Kemenag RI. Transliterasi menggunakan standar akademik (Diwan).',
  ),

  // E. Tasbih, Tahmid, Takbir (33x masing-masing + Tahlil penutup)
  PrayerDhikrItem(
    judul: 'Tasbih (Subhanallah) 33x',
    arabic: 'سُبْحَانَ اللَّهِ',
    latin: 'Subḥānallāh',
    arti: 'Maha Suci Allah (dari segala kekurangan).',
    jumlah: '33 kali — HR. Muslim 597 (Abu Hurairah).',
    referensi: 'HR. Muslim 597, HR. Bukhari 843, Hisnul Muslim 67, Riyadhus Shalihin 1418.',
    catatan: 'Bagian dari dzikir "Tasbih Fatimah" atau "Tasbih setelah salat" yang diriwayatkan dari Abu Hurairah (Muslim 597) dan Ali (Bukhari 843).',
  ),
  PrayerDhikrItem(
    judul: 'Tahmid (Alhamdulillah) 33x',
    arabic: 'الْحَمْدُ لِلَّهِ',
    latin: 'Alḥamdulillāh',
    arti: 'Segala puji bagi Allah.',
    jumlah: '33 kali — HR. Muslim 597.',
    referensi: 'HR. Muslim 597, HR. Bukhari 843, Hisnul Muslim 67, Riyadhus Shalihin 1418.',
    catatan: '',
  ),
  PrayerDhikrItem(
    judul: 'Takbir (Allahu Akbar) 33x (atau 34x)',
    arabic: 'اللَّهُ أَكْبَرُ',
    latin: 'Allāhu Akbar',
    arti: 'Allah Maha Besar.',
    jumlah:
        '33 kali (menurut riwayat Muslim 597) atau 34 kali (menurut riwayat Bukhari 843 dari Ali: "Takbir 34 kali"). '
        'Jumlah total 99 atau 100. Penutup: "La ilaha illallah..." 1x untuk genap 100.',
    referensi: 'HR. Muslim 597 (33x), HR. Bukhari 843 (34x), Hisnul Muslim 67, Riyadhus Shalihin 1418.',
    catatan:
        'Perbedaan riwayat: Muslim dari Abu Hurairah = 33x masing-masing (total 99 + tahlil 1x = 100). '
        'Bukhari dari Ali = Tasbih 33x, Tahmid 33x, Takbir 34x (total 100). Keduanya sahih; praktikkan salah satu.',
  ),

  // F. Tahlil Penutup (La ilaha illallah...)
  PrayerDhikrItem(
    judul: 'Tahlil Penutup (La ilaha illallah...)',
    arabic: 'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
    latin: 'Lā ilāha illallāhu waḥdahū lā syarīka lah, lahul-mulku wa lahul-ḥamdu wa huwa \'alā kulli syay\'in qadīr',
    arti:
        'Tiada tuhan selain Allah, Yang Maha Esa, tiada sekutu bagi-Nya. Milik-Nya segala kerajaan dan pujian, dan Dia Maha Kuasa atas segala sesuatu.',
    jumlah: '1 kali (penutup rangkaian 99/100 dzikir) — HR. Muslim 597, HR. Bukhari 843, Hisnul Muslim 67.',
    referensi: 'HR. Muslim 597, HR. Bukhari 843, Hisnul Muslim 67, Riyadhus Shalihin 1418.',
    catatan: 'Dibaca setelah selesai 33x tasbih, 33x tahmid, 33/34x takbir. Menyempurnakan 100 dzikir.',
  ),

  // G. Doa Perlindungan (A'udzu billahi min ash-shaytan ir-rajim - setelah salam, opsional)
  PrayerDhikrItem(
    judul: 'Ta\'awwuz (Perlindungan dari Syaitan)',
    arabic: 'أَعُوذُ بِاللَّهِ مِنَ الشَّيْطَانِ الرَّجِيمِ',
    latin: 'A\'ūdzu billāhi minasy-syaiṭānir-rajīm',
    arti: 'Aku berlindung kepada Allah dari syaitan yang terkutuk.',
    jumlah: '1 kali (bisa dibaca kapan saja, termasuk setelah salat) — Al-Qur\'an 16:98, HR. Bukhari 3277.',
    referensi: 'Al-Qur\'an An-Nahl 16:98, HR. Bukhari 3277, Muslim 120, Hisnul Muslim 1.',
    catatan: 'Umumnya dibaca sebelum membaca Al-Qur\'an, namun boleh dibaca kapan saja untuk meminta perlindungan.',
  ),

  // H. Doa Perlindungan & Ampunan Lainnya (Sayyidul Istighfar - HR. Bukhari 6306)
  PrayerDhikrItem(
    judul: 'Sayyidul Istighfar (Doa Ampunan Paling Sempurna)',
    arabic: 'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ.',
    latin:
        'Allāhumma anta rabbī lā ilāha illā anta, khalaqtanī wa anā \'abduka, wa anā \'alā \'ahdika wa wa\'dika mā istaṭa\'tu, a\'ūdzu bika min syarri mā ṣana\'tu, abū\'u laka bi ni\'matika \'alayya, wa abū\'u bi zanbī faghfir lī fainnahu lā yaghfiruz-zunūba illā anta.',
    arti:
        'Ya Allah, Engkau Tuhanku, tidak ada tuhan selain Engkau. Engkau menciptakanku dan aku hamba-Mu. '
        'Aku berpegang teguh pada janji-Mu dan perjanjian-Mu sekuat tenaga. '
        'Aku berlindung kepada-Mu dari keburukan perbuatanku. '
        'Aku mengakui nikmat-Mu kepadaku, dan aku mengakui dosaku, maka ampunilah aku, '
        'karena tidak ada yang mengampuni dosa-dosa kecuali Engkau.',
    jumlah: '1 kali (pagi dan petang, atau setelah salat) — HR. Bukhari 6306, Hisnul Muslim 20.',
    referensi: 'HR. Bukhari 6306 (Syaddad bin Aus), Tirmidzi 3393, Nasa\'i 5522, Hisnul Muslim 20, Riyadhus Shalihin 1875.',
    catatan: 'Nabi ﷺ: "Siapa yang membacanya pada siang hari dengan keyakinan, lalu mati pada hari itu sebelum petang, dia termasuk ahli surga. Siapa yang membacanya pada malam hari dengan keyakinan, lalu mati sebelum pagi, dia termasuk ahli surga." (HR. Bukhari 6306).',
  ),
];

/// Kategori untuk filtering UI
enum PrayerDhikrCategory {
  istighfar,
  doaSetelahSalat,
  ayatKursi,
  tasbihTahmidTakbir,
  tahlil,
  lainya,
}

extension PrayerDhikrCategoryLabel on PrayerDhikrCategory {
  String get label {
    switch (this) {
      case PrayerDhikrCategory.istighfar:
        return 'Istighfar';
      case PrayerDhikrCategory.doaSetelahSalat:
        return 'Doa Setelah Salat';
      case PrayerDhikrCategory.ayatKursi:
        return 'Ayat Kursi';
      case PrayerDhikrCategory.tasbihTahmidTakbir:
        return 'Tasbih, Tahmid, Takbir';
      case PrayerDhikrCategory.tahlil:
        return 'Tahlil Penutup';
      case PrayerDhikrCategory.lainya:
        return 'Lainnya';
    }
  }
}

PrayerDhikrCategory categoryOfPrayerDhikr(PrayerDhikrItem item) {
  switch (item.judul) {
    case 'Istighfar (Memohon Ampunan)':
      return PrayerDhikrCategory.istighfar;
    case 'Doa "Allahumma Antas-Salam"':
    case 'Doa Memohon Pertolongan Berdzikir, Bersyukur, dan Beribadah':
      return PrayerDhikrCategory.doaSetelahSalat;
    case 'Ayat Kursi (Al-Baqarah 2:255)':
      return PrayerDhikrCategory.ayatKursi;
    case 'Tasbih (Subhanallah) 33x':
    case 'Tahmid (Alhamdulillah) 33x':
    case 'Takbir (Allahu Akbar) 33x (atau 34x)':
      return PrayerDhikrCategory.tasbihTahmidTakbir;
    case 'Tahlil Penutup (La ilaha illallah...)':
      return PrayerDhikrCategory.tahlil;
    default:
      return PrayerDhikrCategory.lainya;
  }
}
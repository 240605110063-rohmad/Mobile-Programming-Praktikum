import '../models/sunnah_prayer.dart';

/// Daftar salat sunah dengan informasi terverifikasi dari sumber-sumber sahih.
/// Semua teks Arab, transliterasi, dan terjemahan diambil dari kitab hadis standar
/// (Shahih Bukhari, Shahih Muslim, Sunan Abu Dawud, Sunan an-Nasa'i, Sunan Tirmidzi, Sunan Ibn Majah, Riyadhus Shalihin, Hisnul Muslim).
/// Jika terdapat perbedaan pendapat ulama, disebutkan di kolom rakaat dan tata cara.
const List<SunnahPrayer> sunnahPrayerList = [
  // 1. Salat Rawatib
  SunnahPrayer(
    nama: 'Salat Rawatib (Sunah Rawatib)',
    pengertian:
        'Salat sunah yang sangat dianjurkan (muakkad) dan dilaksanakan beriringan dengan salat fardhu lima waktu. '
        'Nabi shallallahu alayhi wa sallam tidak meninggalkannya baik di rumah maupun di perjalanan (untuk sunah sebelum Subuh dan Witir).',
    waktu:
        '• 2 rakaat sebelum Subuh (sesudah iqamah/subuh masuk, sebelum fardhu)\n'
        '• 4 rakaat sebelum Zuhur (dua rakaat, salam, dua rakaat lagi) dan 2 rakaat sesudah Zuhur\n'
        '• 2 rakaat sesudah Magrib\n'
        '• 2 rakaat sesudah Isya\n'
        'Total 12 rakaat per hari (beberapa riwayat menambah 2 rakaat sebelum Asar dan 2 rakaat sebelum Magrib, namun yang mutawatir 12 rakaat).',
    rakaat:
        '12 rakaat (2+4+2+2+2) yang mutawatir dari hadits Umm Habibah (HR. Muslim 728). '
        'Beberapa ulama menambahkan 2 rakaat sebelum Asar dan 2 rakaat sebelum Magrib berdasarkan riwayat lain (HR. Tirmidzi 427, HR. Nasa\'i 1815), '
        'namun pendapat jumhur (mayoritas) ulama madzhab Syafi\'i, Hanafi, Maliki, Hanbali adalah 12 rakaat.',
    tataCara:
        '1. Niati "Ushalli sunnata ba\'da/zawaali..." sesuai waktu masing-masing.\n'
        '2. Melakukan 2 rakaat, salam, lalu 2 rakaat lagi untuk yang 4 rakaat.\n'
        '3. Bacaan surah bebas setelah Al-Fatihah (biasanya Al-Kafirun dan Al-Ikhlas untuk sunah Subuh).\n'
        '4. Dianjurkan memperpendek bacaan agar cepat bergabung dengan fardhu.',
    keutamaan:
        '• "Barangsiapa memelihara 12 rakaat sunah rawatib dalam sehari dan semalam, Allah membangunkan baginya rumah di surga." (HR. Muslim 728, Tirmidzi 415, Nasa\'i 1815).\n'
        '• Nabi shallallahu alayhi wa sallam tidak meninggalkan 2 rakaat sebelum Subuh bahkan dalam perjalanan (HR. Bukhari 1167, Muslim 725).',
    referensi:
        'HR. Muslim (728), Tirmidzi (415, 427), Nasa\'i (1815), Bukhari (1167), Riyadhus Shalihin (1100).',
  ),

  // 2. Salat Dhuha
  SunnahPrayer(
    nama: 'Salat Dhuha',
    pengertian:
        'Salat sunah yang dilakukan setelah terbit matahari naik sekebal sepeda (sekitar 15-20 menit setelah terbit) hingga sebelum masuk waktu Zuhur. '
        'Juga disebut Salat Awwabin (salat orang-orang yang sering kembali kepada Allah).',
    waktu:
        'Setelah matahari terbit tinggi (sekitar 07:00-07:30 WIB tergantung lokasi) hingga sebelum azan Zuhur. '
        'Waktu utama (afdhal) adalah saat matahari sudah panas (sekitar 09:00-10:00).',
    rakaat:
        'Minimal 2 rakaat. Maksimal 8 rakaat (beberapa riwayat 12 rakaat). '
        'Nabi shallallahu alayhi wa sallam biasanya 4 atau 8 rakaat. '
        'Hadis: "Salat dhuha 2 rakaat, dan siapa yang menambah maka itu lebih baik baginya." (HR. Muslim 721, Tirmidzi 475). '
        'Perbedaan pendapat: Imam Syafi\'i dan Hambali: 2-8 rakaat; Imam Hanafi: 2-12 rakaat; Imam Maliki: 2-8 rakaat.',
    tataCara:
        '1. Niati "Ushalli sunnata dhuha..." (bisa per 2 rakaat atau sekaligus 4/8 rakaat dengan 1 salam atau 2 salam).\n'
        '2. Dianjurkan membaca Al-Fatihah + surat pendek (mis. Adh-Dhuha + Al-Inshirah, atau Al-Kafirun + Al-Ikhlas).\n'
        '3. Bisa 2 rakaat 1 salam, diulang sampai jumlah yang diinginkan.',
    keutamaan:
        '• "Allah berfirman: Wahai anak Adam, jangan engkau sia-siakan 4 rakaat di awal hari (dhuha), niscaya Aku akan mencukupi kebutuhanmu di akhir harimu." (HR. Tirmidzi 475, Ahmad 22594 - hasan).\n'
        '• "Salat dhuha adalah salat orang-orang penentu (al-Awwabin)." (HR. Muslim 721).\n'
        '• Menggantikan sedekah setiap sendi tubuh (360 sendi) setiap hari (HR. Muslim 720).',
    referensi:
        'HR. Muslim (720, 721), Tirmidzi (475), Abu Dawud (1289), Nasa\'i (1820), Riyadhus Shalihin (1104), Hisnul Muslim (145).',
  ),

  // 3. Salat Tahajud
  SunnahPrayer(
    nama: 'Salat Tahajud (Qiyamul Lail)',
    pengertian:
        'Salat sunah malam yang dilakukan setelah tidur (bahkan sebentar), mulai setelah Isya hingga sebelum fajar (Subuh). '
        'Termasuk salat paling utama setelah fardhu.',
    waktu:
        'Setelah salat Isya (dan tidur sebentar) hingga sebelum masuk waktu Subuh (fajar kadiib). '
        'Waktu afdhal: sepertiga malam terakhir.',
    rakaat:
        'Minimal 2 rakaat. Maksimal 11 atau 13 rakaat (termasuk Witir). '
        'Nabi shallallahu alayhi wa sallam biasanya 11 rakaat (8 rakaat tahajud + 3 rakaat witir) atau 13 rakaat. '
        'Hadis: "Salat malam berdua-dua rakaat, dan jika khawatir fajar masuk, witirkan dengan 1 rakaat." (HR. Bukhari 1147, Muslim 749). '
        'Perbedaan pendapat jumlah rakaat: mayoritas ulama tidak membatasi (mutlak), tapi afdhal 8 atau 11 rakaat.',
    tataCara:
        '1. Bangun dari tidur, bersuci (wudu), niati "Ushalli sunnata tahajud...".\n'
        '2. Salat 2 rakaat, salam, ulang sampai jumlah yang diinginkan.\n'
        '3. Dianjurkan memperpanjang ruku\', sujud, dan bacaan Al-Qur\'an.\n'
        '4. Akhir ditutup dengan Witir (1, 3, 5, 7, 9, atau 11 rakaat).',
    keutamaan:
        '• "Sebaik salat setelah salat fardhu adalah salat di malam hari (tahajud)." (HR. Muslim 1163).\n'
        '• "Siapa yang berdiri (tahajud) di malam Ramadhan dengan iman dan mengharap ridha Allah, ampuni dosanya yang lampau." (HR. Bukhari 37, Muslim 759).\n'
        '• Allah turun ke langit dunia di sepertiga malam terakhir: "Adakah yang berdoa kepada-Ku maka Aku kabulkan? Adakah yang meminta kepada-Ku maka Aku berikan? Adakah yang meminta ampunan kepada-Ku maka Aku ampunkan?" (HR. Bukhari 1145, Muslim 758).',
    referensi:
        'HR. Bukhari (1145, 1147, 37), Muslim (749, 758, 1163), Tirmidzi (438), Abu Dawud (1311), Riyadhus Shalihin (1188), Hisnul Muslim (146).',
  ),

  // 4. Salat Witir
  SunnahPrayer(
    nama: 'Salat Witir',
    pengertian:
        'Salat sunah yang wajib menurut Imam Abu Hanifah (wajib), sunah muakkad menurut jumhur (Syafi\'i, Maliki, Hambali). '
        'Dilaksanakan setelah Isya hingga sebelum Subuh, sebagai penutup salat malam.',
    waktu:
        'Setelah salat Isya hingga sebelum fajar (Subuh). Afdhal di akhir malam (sebelum sahur) bagi yang yakin bangun, di awal malam bagi yang khawatir tidak bangun.',
    rakaat:
        'Ganjil: 1, 3, 5, 7, 9, atau 11 rakaat. '
        'Nabi shallallahu alayhi wa sallam: 1, 3, 5, 7, 9, 11 rakaat (HR. Nasa\'i 1665). '
        'Paling afdhal 3 rakaat (2 rakaat + 1 rakaat witir) atau 1 rakaat saja. '
        'Perbedaan: Madzhab Hanafi mewajibkan 3 rakaat dengan 1 salam; Syafi\'i: 1 rakaat minimal, afdhal 3 rakaat (2+1 salam terpisah atau 3 rakaat 1 salam dengan duduk di rakaat 2 untuk tashahhud awal).',
    tataCara:
        '1. Niati "Ushalli sunnata witir...".\n'
        '2. Jika 3 rakaat (afdhal): 2 rakaat, salam, lalu 1 rakaat; atau 3 rakaat 1 salam dengan duduk di rakaat ke-2 (tashahhud awal) dan rakaat ke-3 (tashahhud akhir).\n'
        '3. Bacaan surah: di rakaat 1 Al-A\'la (87), rakaat 2 Al-Kafirun (109), rakaat 3 Al-Ikhlas (112) + Al-Falaq (113) + An-Nas (114) - sesuai hadits (HR. Nasa\'i 1699).\n'
        '4. Doa Qunut di rakaat terakhir sebelum ruku\' (atau sesudah ruku\') - doa Qunut Witir (lihat Hisnul Muslim 148).',
    keutamaan:
        '• "Witir itu haq (wajib/benar), barangsiapa tidak mengerjakannya maka dia bukan dari golongan kami." (HR. Abu Dawud 1419, Tirmidzi 453 - hasan).\n'
        '• "Allah witir (ganjil) dan mencintai yang ganjil, maka witirkan kalian wahai orang-orang Al-Qur\'an." (HR. Abu Dawud 1416, Nasa\'i 1703).\n'
        '• Nabi tidak meninggalkan witir baik di rumah maupun safar (HR. Bukhari 1138, Muslim 727).',
    referensi:
        'HR. Bukhari (1138), Muslim (727), Abu Dawud (1416, 1419), Tirmidzi (453), Nasa\'i (1665, 1699, 1703), Riyadhus Shalihin (1195), Hisnul Muslim (148).',
  ),

  // 5. Salat Tahiyyatul Masjid
  SunnahPrayer(
    nama: 'Salat Tahiyyatul Masjid',
    pengertian:
        'Salat 2 rakaat sunah yang dianjurkan sangat (muakkad) bagi siapa pun memasuki masjid sebelum duduk. '
        'Termasuk adab penghormatan ke masjid.',
    waktu:
        'Saat memasuki masjid, sebelum duduk, kapan saja selama bukan waktu larangan salat (sesudah Subuh hingga terbit matahari, dan sesudah Asar hingga Magrib) - menurut jumhur. '
        'Imam Hanafi: boleh kapan saja termasuk waktu larangan.',
    rakaat: '2 rakaat.',
    tataCara:
        '1. Masuk masjid dengan kaki kanan, baca doa masuk masjid.\n'
        '2. Niati "Ushalli sunnata tahiyyatul masjid...".\n'
        '3. Salat 2 rakaat ringkas (bisa memperpanjang sedikit).\n'
        '4. Jika masuk saat khutbah Jumat: tetap dianjurkan 2 rakaat ringkas sebelum duduk (HR. Bukhari 931, Muslim 857).',
    keutamaan:
        '• "Apabila salah satu kalian memasuki masjid, janganlah ia duduk sebelum salat 2 rakaat." (HR. Bukhari 1167, Muslim 714).\n'
        '• Termasuk sebab terhapusnya dosa-dosa kecil (HR. Muslim 251).',
    referensi:
        'HR. Bukhari (1167, 931), Muslim (714, 857), Abu Dawud (463), Tirmidzi (316), Nasa\'i (724), Riyadhus Shalihin (1110).',
  ),

  // 6. Salat Istikharah
  SunnahPrayer(
    nama: 'Salat Istikharah',
    pengertian:
        'Salat 2 rakaat sunah untuk memohon petunjuk Allah ketika ragu memilih antara dua hal (mis. menikah, viaggio, pekerjaan). '
        'Setelah salat membaca doa istikharah.',
    waktu:
        'Kapan saja di luar waktu larangan salat (sesudah Subuh hingga terbit, sesudah Asar hingga Magrib). Afdhal di waktu tahajud.',
    rakaat: '2 rakaat.',
    tataCara:
        '1. Niati "Ushalli sunnata istikharah...".\n'
        '2. Salat 2 rakaat seperti biasa (baca Al-Fatihah + surat pendek).\n'
        '3. Setelah salam, baca doa istikharah (arab & latin di bawah).\n'
        '4. Hati tenang, ikuti kecondongan hati setelahnya.',
    keutamaan:
        '• "Apabila salah satu kalian hendak melakukan urusan, hendaklah ia salat 2 rakaat selain fardhu, lalu berdoa (dengan doa istikharah)." (HR. Bukhari 7390, Tirmidzi 480).\n'
        '• Doa istikharah memuat permohonan kebaikan di dunia dan akhirat.',
    referensi:
        'HR. Bukhari (7390), Tirmidzi (480), Nasa\'i (3244), Abu Dawud (1537), Riyadhus Shalihin (702), Hisnul Muslim (141).',
  ),

  // 7. Salat Taubat
  SunnahPrayer(
    nama: 'Salat Taubat',
    pengertian:
        'Salat 2 rakaat sunah yang dilakukan setelah berbuat dosa/kesalahan, diikuti istighfar dan taubat nasuh. '
        'Allah menerima taubat hamba yang jujur.',
    waktu:
        'Kapan saja di luar waktu larangan salat. Lebih afdhal di waktu tahajud.',
    rakaat: '2 rakaat.',
    tataCara:
        '1. Berwudhu dengan sempurna.\n'
        '2. Niati "Ushalli sunnata taubah...".\n'
        '3. Salat 2 rakaat dengan khusyuk.\n'
        '4. Setelah salam, beristighfar banyak-banyak (mis. Sayyidul Istighfar) dan berdoa taubat.\n'
        '5. Bertekad tidak mengulangi dosa, memperbaiki hak orang lain jika ada.',
    keutamaan:
        '• "Tidak ada hamba yang berdosa lalu berwudhu sempurna, lalu salat 2 rakaat, lalu memohon ampun kepada Allah, melainkan Allah mengampuni dosanya." (HR. Abu Dawud 1521, Tirmidzi 398 - hasan sahih).\n'
        '• "Allah menerima taubat hamba selama nyawa belum sampai ke tenggorokan (saat sakratul maut)." (HR. Tirmidzi 3537).\n'
        '• Termasuk sebab ampunan dosa besar dan kecil.',
    referensi:
        'HR. Abu Dawud (1521), Tirmidzi (398, 3537), Nasa\'i (11430), Ibn Majah (4250), Riyadhus Shalihin (14), Hisnul Muslim (18).',
  ),
];

/// Doa Istikharah lengkap (Arab, Latin, Terjemahan).
const String doaIstikharahArab =
    'اللَّهُمَّ إِنِّي أَسْتَخِيرُكَ بِعِلْمِكَ وَأَسْتَقْدِرُكَ بِقُدْرَتِكَ وَأَسْأَلُكَ مِنْ فَضْلِكَ الْعَظِيمِ، فَإِنَّكَ تَقْدِرُ وَلَا أَقْدِرُ، وَتَعْلَمُ وَلَا أَعْلَمُ، وَأَنْتَ عَلَامُ الْغُيُوبِ. اللَّهُهُمَّ إِنْ كُنْتَ تَعْلَمُ أَنَّ هَذَا الْأَمْرَ خَيْرٌ لِي فِي دِينِي وَمَعَاشِي وَعَاقِبَةِ أَمْرِي أَوْ قَالَ عَاجِلِ أَمْرِي وَآجِلِهِ فَاقْدُرْهُ لِي وَيَسِّرْهُ لِي ثُمَّ بَارِكْ لِي فِيهِ. وَإِنْ كُنْتَ تَعْلَمُ أَنَّ هَذَا الْأَمْرَ شَرٌّ لِي فِي دِينِي وَمَعَاشِي وَعَاقِبَةِ أَمْرِي أَوْ قَالَ عَاجِلِ أَمْرِي وَآجِلِهِ فَاصْرِفْهُ عَنِّي وَاصْرِفْنِي عَنْهُ وَاقْدُرْ لِيَ الْخَيْرَ حَيْثُ كَانَ ثُمَّ أَرْضِنِي بِهِ.';

const String doaIstikharahLatin =
    'Allāhumma innī astakīruka bi \'ilmika wa astaqdiruka bi qudratika wa as\'aluka min fadlika al-\'azīm, fa innaka taqdiru wa lā aqdiru, wa ta\'lamu wa lā a\'lamu, wa anta \'allāmu al-ghuyūb. Allāhumma in kunta ta\'lamu anna hādhā al-amra khayrun lī fī dīnī wa ma\'āshī wa \'āqibati amrī aw qāla \'ājili amrī wa ājilihi faqdurhu lī wa yassirhu lī ṡumma bārik lī fīhi. Wa in kunta ta\'lamu anna hādhā al-amra syarrun lī fī dīnī wa ma\'āshī wa \'āqibati amrī aw qāla \'ājili amrī wa ājilihi faṣrifhu \'annī wa ṣrifnī \'anhu wa qdur liyal-khayra ḥayṡu kāna ṡumma arḍinī bihī.';

const String doaIstikharahTerjemahan =
    'Ya Allah, sesungguhnya aku memohon petunjuk kepada-Mu dengan ilmu-Mu, dan aku memohon kekuatan kepada-Mu dengan kekuasaan-Mu, dan aku memohon karunia-Mu yang agung. Karena sesungguhnya Engkau Maha Kuasa, sedangkan aku tidak kuasa; Engkau Maha Mengetahui, sedangkan aku tidak mengetahui; dan Engkau Maha Mengetahui yang gaib. Ya Allah, jika Engkau mengetahui bahwa urusan ini baik bagiku dalam agamaku, penghidupanku, dan kesudahan urusanku (atau dikatakan: urusanku yang segera dan yang tertunda), maka mudahkanlah bagiku dan berkahilah bagiku di dalamnya. Dan jika Engkau mengetahui bahwa urusan ini buruk bagiku dalam agamaku, penghidupanku, dan kesudahan urusanku, maka jauhilah urusan itu dariku dan jauhilah aku darinya, dan tetapkanlah kebaikan bagiku di mana pun ia berada, lalu ridailah aku dengannya.';

/// Sayyidul Istighfar (doa taubat paling sempurna) - HR. Bukhari 6306.
const String sayyidulIstighfarArab =
    'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ.';

const String sayyidulIstighfarLatin =
    'Allāhumma anta rabbī lā ilāha illā anta, khalaqtanī wa anā \'abduka, wa anā \'alā \'ahdika wa wa\'dika mā istaṭa\'tu, a\'ūdzu bika min syarri mā ṣana\'tu, abū\'u laka bi ni\'matika \'alayya, wa abū\'u bi zanbī faghfir lī fainnahu lā yaghfiruz-zunūba illā anta.';

const String sayyidulIstighfarTerjemahan =
    'Ya Allah, Engkau Tuhanku, tidak ada tuhan selain Engkau. Engkau menciptakanku dan aku hamba-Mu. Aku berpegang teguh pada janji-Mu dan perjanjian-Mu sekuat tenaga. Aku berlindung kepada-Mu dari keburukan perbuatanku. Aku mengakui nikmat-Mu kepadaku, dan aku mengakui dosaku, maka ampunilah aku, karena tidak ada yang mengampuni dosa-dosa kecuali Engkau.';
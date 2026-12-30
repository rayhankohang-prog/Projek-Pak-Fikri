import 'dart:math' as math;
import '../data/tkpi_pangan.dart';
import '../models/catatan.dart';
import '../models/profil.dart';
import '../utils/helper.dart';
import 'info_makanan.dart';
import 'model_intent.dart';
import 'susun_menu.dart';

class PesanChat {
  final String teks;
  final bool dariUser;
  // Pertanyaan cepat yang ditawarkan setelah pesan ini
  final List<String> saran;
  const PesanChat(this.teks, {this.dariUser = false, this.saran = const []});
}

class KonteksChat {
  final Profil profil;
  final Catatan? terbaru;
  const KonteksChat({required this.profil, required this.terbaru});
  bool get anak => profil.anak;
}

// Antarmuka mesin jawaban. Tampilan chat hanya bergantung pada kelas ini,
// jadi mesin berbasis aturan di bawah dapat diganti mesin AI (REST API) nanti.
abstract class MesinChat {
  PesanChat sambutan(KonteksChat k);
  Future<PesanChat> jawab(String masukan, KonteksChat k);
}

// Mesin berbasis aturan: jawaban disusun dari data TKPI dan pedoman Kemenkes.
// Berjalan tanpa internet dan tidak memberi saran medis.
class MesinAturan implements MesinChat {
  final math.Random _acak;
  MesinAturan({math.Random? acak}) : _acak = acak ?? math.Random();

  static const saranDewasa = [
    'Ide menu sehari',
    'Target kalori saya',
    'Kalori nasi putih',
    'Kalori ayam geprek',
    'Kalori dimsum',
    'Sumber protein',
    'Camilan sehat',
    'Air minum',
    'Isi Piringku',
    'Tips diet aman',
    'Tips bulking sehat',
  ];

  static const saranAnak = [
    'Contoh menu anak',
    'Camilan sehat',
    'Sumber protein',
    'Cara agar anak mau makan sayur',
    'Minuman untuk anak',
    'Kapan ke tenaga kesehatan',
  ];

  static const _kataMedis = [
    'obat', 'dosis', 'suplemen', 'vitamin', 'diabetes', 'kencing manis',
    'kolesterol', 'hipertensi', 'darah tinggi', 'asam urat', 'hamil',
    'menyusui', 'alergi', 'maag', 'gerd', 'ginjal', 'jantung', 'penyakit',
    'sakit', 'diagnosis', 'diagnosa', 'gejala', 'infeksi', 'mual', 'muntah',
  ];

  static bool _memuat(String t, List<String> kata) => kata.any((k) => t.contains(k));

  static bool medis(String t) => _memuat(t, _kataMedis);

  // Makanan jadi yang terakhir ditanyakan, untuk pertanyaan lanjutan
  List<String> _terakhir = const [];

  List<String> _saran(KonteksChat k) => k.anak ? saranAnak : saranDewasa;

  @override
  PesanChat sambutan(KonteksChat k) {
    final nama = k.profil.nama;
    final isi = k.anak
        ? 'Halo! Aku asisten gizi untuk $nama. Aku bisa memberi contoh menu, ide camilan, dan tips gizi umum untuk anak.\n\nAku bukan tenaga kesehatan. Untuk soal berat badan atau kondisi kesehatan anak, aku akan mengarahkan ke puskesmas, dokter anak, atau klinik.'
        : 'Halo! Aku asisten gizi untuk $nama. Aku bisa membantu menyusun ide menu sesuai target kalori, memberi tips gizi, dan menjelaskan pedoman makan sehat.\n\nAku bukan tenaga kesehatan, jadi tidak memberi saran obat, suplemen, atau penyakit tertentu.';
    return PesanChat(isi, saran: _saran(k));
  }

  @override
  Future<PesanChat> jawab(String masukan, KonteksChat k) async {
    final t = masukan.toLowerCase().trim();
    if (t.isEmpty) return sambutan(k);
    if (_memuat(t, _kataMedis)) return _medis(k);
    final disebut = cariMakananJadi(t).hasil;
    if (disebut.isNotEmpty) {
      _terakhir = [for (final x in disebut) x.nama];
    } else if (!k.anak && _terakhir.isNotEmpty && RegExp(r'goreng|kukus|steam|rebus').hasMatch(t) && cariPangan(t).isEmpty) {
      return PesanChat(
        'Tidak sama. Yang digoreng menyerap minyak, jadi kalorinya lebih tinggi daripada yang dikukus atau direbus. '
        'Angka ${_terakhir.join(', ')} yang tadi belum dibedakan per cara masak, jadi anggap versi goreng lebih tinggi.',
        saran: _saran(k),
      );
    }
    final info = jawabInfoMakanan(t, anak: k.anak);
    if (info != null) return PesanChat(info, saran: _saran(k));
    // Model menebak maksud, lalu diteruskan ke aturan lewat kata kuncinya.
    // Bila model ragu, teks asli yang dipakai.
    final maksud = tebakMaksud(t).maksud;
    if (maksud == 'sapaan') return sambutan(k);
    final kunci = _kataKunci[maksud] ?? t;
    if (!k.anak) return _jawabDewasa(kunci, k);
    // Anak: soal berat badan tetap diarahkan ke tenaga kesehatan
    return _jawabAnak(_memuat(t, _kataBerat) ? t : kunci, k);
  }

  static const _kataKunci = {
    'menu': 'menu',
    'target': 'target',
    'protein': 'protein',
    'camilan': 'camilan',
    'minum': 'minum',
    'batas': 'gula',
    'piring': 'piring',
    'diet': 'diet',
    'bulking': 'bulking',
    'sayur': 'sayur',
    'periksa': 'dokter',
  };

  static const _kataBerat = [
    'diet', 'bulking', 'turun', 'naik', 'kurus', 'gemuk', 'obesitas',
    'langsing', 'otot', 'berat',
  ];

  // ---------------------------------------------------------------- umum
  PesanChat _medis(KonteksChat k) {
    return PesanChat(
      'Pertanyaan seperti ini menyangkut kondisi kesehatan, jadi sebaiknya dijawab langsung oleh dokter atau ahli gizi yang bisa memeriksa kondisi yang sebenarnya. Aku hanya bisa memberi informasi gizi umum.',
      saran: _saran(k),
    );
  }

  PesanChat _tidakPaham(KonteksChat k) {
    return PesanChat(
      'Maaf, aku belum paham pertanyaan itu. Coba pilih salah satu topik di bawah, atau tulis dengan kata kunci seperti menu, camilan, protein, minum, atau isi piringku.',
      saran: _saran(k),
    );
  }

  static const _isiPiringku =
      'Isi Piringku (Kemenkes):\n• Separuh piring diisi sayur dan buah, dengan sayur lebih banyak daripada buah.\n• Separuh lainnya diisi makanan pokok dan lauk-pauk, dengan makanan pokok lebih banyak daripada lauk.\n• Artinya kira-kira: makanan pokok dan sayur masing-masing sepertiga piring, lauk dan buah masing-masing seperenam piring.\n• Pilih air putih sebagai minuman utama.';

  static const _batasHarian =
      'Batas harian menurut pedoman Kemenkes:\n• Gula: paling banyak 4 sendok makan (sekitar 50 gram).\n• Garam: paling banyak 1 sendok teh.\n• Lemak atau minyak: paling banyak 5 sendok makan.\nBaca label kemasan agar tahu kandungannya.';

  List<Pangan> _kelompok(List<String> kel) =>
      daftarPangan.where((p) => kel.contains(p.kelompok)).toList();

  String _sumberProtein({required bool denganKalori}) {
    final l = _kelompok(['hewani', 'nabati'])
      ..sort((a, b) => b.protein.compareTo(a.protein));
    final b = StringBuffer();
    b.writeln(denganKalori
        ? 'Sumber protein (nilai per 100 gram bahan, data TKPI Kemenkes):'
        : 'Sumber protein yang baik untuk dijadikan lauk:');
    for (final p in l) {
      b.writeln(denganKalori
          ? '• ${p.nama}: ${fmt1(p.protein)} g protein, ${fmtInt(p.kkal.round())} kkal'
          : '• ${p.nama}');
    }
    b.write(denganKalori
        ? 'Nilai untuk bahan segar atau mentah, kecuali yang tertulis direbus. Pilih cara memasak yang dikukus, direbus, atau dipanggang.'
        : 'Variasikan lauk hewani dan nabati. Pilih yang dikukus, direbus, atau dipanggang.');
    return b.toString();
  }

  // ------------------------------------------------------------- dewasa
  HasilProgram? _program(KonteksChat k) {
    final c = k.terbaru;
    if (c == null || c.anak) return null;
    return Kalkulator.hitungProgram(
      kaloriHarian: c.kalori,
      bmr: c.bmr.toDouble(),
      bmi: c.bmi,
      program: k.profil.program,
      intensitas: k.profil.intensitas,
    );
  }

  String _labelProgram(Profil p) {
    if (p.program == 'Pertahankan') return 'mempertahankan berat badan';
    return '${p.program.toLowerCase()} ${p.intensitas.toLowerCase()}';
  }

  PesanChat _perluData(KonteksChat k) {
    return PesanChat(
      'Aku perlu data BMI dan kalori kamu dulu supaya jawabannya sesuai. Isi berat badan di menu Hitung, lalu tanyakan lagi ya.',
      saran: const ['Isi Piringku', 'Sumber protein', 'Camilan sehat', 'Air minum'],
    );
  }

  PesanChat _menuDewasa(KonteksChat k) {
    final h = _program(k);
    if (h == null) return _perluData(k);
    final menu = SusunMenu.harian(h.target.toDouble(), _acak);
    final b = StringBuffer();
    b.writeln('Contoh menu sehari untuk target ${fmtInt(h.target)} kkal (${_labelProgram(k.profil)}):');
    b.writeln();
    b.write(SusunMenu.teks(menu, h.target.toDouble()));
    if (h.peringatan.isNotEmpty) {
      b.writeln();
      b.writeln();
      b.write('Catatan: ${h.peringatan.join(' ')}');
    }
    return PesanChat(b.toString(), saran: const [
      'Menu lain',
      'Sumber protein',
      'Camilan sehat',
      'Isi Piringku',
    ]);
  }

  PesanChat _targetDewasa(KonteksChat k) {
    final c = k.terbaru;
    final h = _program(k);
    if (c == null || h == null) return _perluData(k);
    final b = StringBuffer();
    b.writeln('Ringkasan target kamu (dari catatan ${c.tanggal}):');
    b.writeln('• BMR: ${fmtInt(c.bmr)} kkal');
    b.writeln('• Kebutuhan kalori harian: ${fmtInt(c.kalori)} kkal');
    b.writeln('• Program: ${_labelProgram(k.profil)}');
    b.write('• Target kalori: ${fmtInt(h.target)} kkal per hari');
    if (h.penyesuaian != 0) {
      b.write(' (${h.penyesuaian > 0 ? '+' : '-'}${h.penyesuaian.abs()} kkal, perkiraan ${h.kgPerMinggu > 0 ? '+' : '-'}${fmt1(h.kgPerMinggu.abs())} kg per minggu)');
    }
    b.writeln();
    b.write('Program bisa diubah di menu Program.');
    return PesanChat(b.toString(), saran: const ['Ide menu sehari', 'Tips diet aman', 'Tips bulking sehat']);
  }

  PesanChat _camilanDewasa(KonteksChat k) {
    final b = StringBuffer();
    b.writeln('Ide camilan sehat (perkiraan kalori dari TKPI Kemenkes):');
    for (final kode in ['ER074', 'ER004', 'JP011', 'CP013', 'BP011']) {
      final p = daftarPangan.firstWhere((x) => x.kode == kode);
      b.writeln('• ${p.nama} ${p.porsi} g (${fmtInt(p.kkalUntuk(p.porsi).round())} kkal)');
    }
    b.write('Pilih yang tidak digoreng dan rendah gula. Camilan cocok diletakkan di antara jam makan utama.');
    return PesanChat(b.toString(), saran: const ['Ide menu sehari', 'Isi Piringku']);
  }

  PesanChat _dietDewasa(KonteksChat k) {
    final h = _program(k);
    final b = StringBuffer();
    b.writeln('Tips menjalankan diet dengan aman:');
    b.writeln('• Defisit kalori kecil: aplikasi memakai 250 kkal (ringan) atau 500 kkal (sedang) per hari, sekitar 0,2 sampai 0,45 kg per minggu.');
    b.writeln('• Jangan makan di bawah BMR. Aplikasi menjaga target tidak lebih rendah dari BMR.');
    b.writeln('• Tetap ikuti Isi Piringku: separuh piring sayur dan buah, cukup lauk sumber protein.');
    b.writeln('• Pilih air putih, batasi minuman manis dan gorengan.');
    b.writeln('• Tidur cukup dan tetap aktif bergerak setiap hari.');
    b.write('• Hentikan dan konsultasi ke tenaga kesehatan bila lemas atau pusing berkepanjangan, atau bila punya kondisi kesehatan tertentu.');
    if (h != null && h.peringatan.isNotEmpty) {
      b.writeln();
      b.writeln();
      b.write('Catatan untuk kamu: ${h.peringatan.join(' ')}');
    }
    return PesanChat(b.toString(), saran: const ['Ide menu sehari', 'Target kalori saya', 'Air minum']);
  }

  PesanChat _bulkingDewasa(KonteksChat k) {
    final h = _program(k);
    final b = StringBuffer();
    b.writeln('Tips menaikkan berat badan dengan sehat:');
    b.writeln('• Surplus kalori kecil: aplikasi memakai 250 kkal (ringan) atau 500 kkal (sedang) per hari, sekitar 0,2 sampai 0,45 kg per minggu.');
    b.writeln('• Utamakan makanan padat gizi seperti telur, ikan, tempe, tahu, kacang-kacangan, susu atau yoghurt, serta nasi atau ubi.');
    b.writeln('• Makan teratur dengan selingan di antara waktu makan, bukan sekaligus banyak.');
    b.writeln('• Latihan beban dan aktivitas fisik membantu tambahan energi dipakai membentuk otot.');
    b.write('• Tidur cukup, dan konsultasi ke tenaga kesehatan bila berat sulit naik atau ada kondisi kesehatan tertentu.');
    if (h != null && h.peringatan.isNotEmpty) {
      b.writeln();
      b.writeln();
      b.write('Catatan untuk kamu: ${h.peringatan.join(' ')}');
    }
    return PesanChat(b.toString(), saran: const ['Ide menu sehari', 'Target kalori saya', 'Sumber protein']);
  }

  PesanChat _jawabDewasa(String t, KonteksChat k) {
    if (_memuat(t, ['menu', 'makan apa', 'resep', 'sarapan', 'makan siang', 'makan malam'])) {
      return _menuDewasa(k);
    }
    if (_memuat(t, ['target', 'kalori saya', 'berapa kalori', 'kebutuhan kalori'])) {
      return _targetDewasa(k);
    }
    if (_memuat(t, ['protein', 'lauk'])) {
      return PesanChat(_sumberProtein(denganKalori: true),
          saran: const ['Ide menu sehari', 'Camilan sehat', 'Isi Piringku']);
    }
    if (_memuat(t, ['camilan', 'snack', 'ngemil', 'selingan'])) return _camilanDewasa(k);
    if (_memuat(t, ['minum', 'air putih', 'cairan', 'hidrasi'])) {
      return PesanChat(
        'Pedoman Kemenkes (Isi Piringku) menganjurkan minum air putih sekitar 8 gelas per hari, atau kurang lebih 2 liter. Tambah saat cuaca panas atau setelah banyak berkeringat.\n\nPilih air putih sebagai minuman utama dan batasi minuman manis. Kebutuhan tiap orang berbeda, dan sebagian kondisi kesehatan membutuhkan pembatasan cairan, jadi tanyakan ke tenaga kesehatan bila ragu.',
        saran: const ['Isi Piringku', 'Camilan sehat', 'Ide menu sehari'],
      );
    }
    if (_memuat(t, ['gula', 'garam', 'lemak', 'minyak'])) {
      return PesanChat(_batasHarian, saran: const ['Isi Piringku', 'Air minum']);
    }
    if (_memuat(t, ['piring', 'porsi', 'gizi seimbang', 'sayur', 'buah'])) {
      return PesanChat('$_isiPiringku\n\n$_batasHarian',
          saran: const ['Ide menu sehari', 'Sumber protein', 'Air minum']);
    }
    if (_memuat(t, ['bulking', 'naik berat', 'menaikkan', 'menambah berat', 'otot'])) {
      return _bulkingDewasa(k);
    }
    if (_memuat(t, ['diet', 'turun berat', 'menurunkan', 'langsing'])) return _dietDewasa(k);
    return _tidakPaham(k);
  }

  // --------------------------------------------------------------- anak
  PesanChat _anakKonsultasi(KonteksChat k) {
    final c = k.terbaru;
    final b = StringBuffer();
    b.writeln('Untuk anak, pengaturan berat badan (diet atau menaikkan berat) sebaiknya dikonsultasikan ke puskesmas, dokter anak, atau klinik terdekat, karena anak masih dalam masa tumbuh.');
    b.writeln();
    b.write('Aplikasi ini tidak memberi target kalori atau program diet untuk anak.');
    if (c != null && c.anak && c.kategori != 'Gizi baik') {
      b.writeln();
      b.writeln();
      b.write('Status gizi terakhir ${k.profil.nama} adalah ${c.kategori.toLowerCase()}, jadi pemeriksaan ke tenaga kesehatan sangat dianjurkan.');
    }
    return PesanChat(b.toString(), saran: const ['Kapan ke tenaga kesehatan', 'Contoh menu anak', 'Camilan sehat']);
  }

  PesanChat _jawabAnak(String t, KonteksChat k) {
    if (_memuat(t, [
      'diet', 'bulking', 'turun berat', 'naik berat', 'menurunkan', 'menaikkan',
      'menambah berat', 'kurus', 'gemuk', 'obesitas', 'langsing', 'otot',
    ])) {
      return _anakKonsultasi(k);
    }
    if (_memuat(t, ['kapan', 'dokter', 'puskesmas', 'klinik', 'tenaga kesehatan'])) {
      return const PesanChat(
        'Sebaiknya periksakan anak ke tenaga kesehatan bila:\n• Berat badan turun, atau tidak naik dalam beberapa pengukuran berturut-turut.\n• Nafsu makan menurun lama atau anak sering sakit.\n• Anak tampak lemas, mudah lelah, atau pertumbuhannya terasa tertinggal dari teman sebayanya.\n• Orang tua merasa khawatir. Tidak perlu menunggu hasil aplikasi berubah.',
        saran: ['Contoh menu anak', 'Camilan sehat'],
      );
    }
    if (_memuat(t, ['menu', 'makan apa', 'resep', 'sarapan', 'makan siang', 'makan malam'])) {
      return PesanChat(SusunMenu.teksAnak(_acak),
          saran: const ['Menu lain', 'Camilan sehat', 'Sumber protein']);
    }
    if (_memuat(t, ['protein', 'lauk'])) {
      return PesanChat(_sumberProtein(denganKalori: false),
          saran: const ['Contoh menu anak', 'Camilan sehat']);
    }
    if (_memuat(t, ['camilan', 'snack', 'ngemil', 'selingan'])) {
      return const PesanChat(
        'Ide camilan sehat untuk anak:\n• Buah potong (pisang, pepaya, apel, jeruk)\n• Telur rebus\n• Ubi atau jagung rebus\n• Yoghurt atau susu, tanpa tambahan gula\n• Kacang tanah rebus (untuk anak yang sudah besar)\n\nBatasi jajanan manis, gorengan, dan minuman bergula, terutama menjelang jam makan.',
        saran: ['Contoh menu anak', 'Minuman untuk anak'],
      );
    }
    if (_memuat(t, ['sayur', 'susah makan', 'tidak mau', 'tak mau', 'buah'])) {
      return const PesanChat(
        'Beberapa cara membiasakan anak makan sayur:\n• Ajak anak memilih dan membantu menyiapkan sayur.\n• Mulai dari porsi kecil dan sajikan dengan warna menarik.\n• Beri contoh: orang tua juga makan sayur di meja makan.\n• Ulangi menyajikan tanpa memaksa. Anak sering butuh beberapa kali mencoba.\n• Padukan sayur dengan makanan yang sudah disukai.\n\nSayur dan buah mengisi separuh piring pada pedoman Isi Piringku.',
        saran: ['Contoh menu anak', 'Camilan sehat'],
      );
    }
    if (_memuat(t, ['minum', 'air putih', 'cairan', 'susu'])) {
      return const PesanChat(
        'Jadikan air putih minuman utama anak, dan batasi minuman manis seperti sirup, teh manis, atau minuman kemasan. Jumlah yang cukup tergantung usia, cuaca, dan aktivitas anak. Susu dan yoghurt boleh diberikan sebagai bagian dari menu, tanpa tambahan gula berlebih.',
        saran: ['Camilan sehat', 'Contoh menu anak'],
      );
    }
    if (_memuat(t, ['piring', 'porsi', 'gizi seimbang'])) {
      return PesanChat(_isiPiringku, saran: const ['Contoh menu anak', 'Sumber protein']);
    }
    return _tidakPaham(k);
  }
}

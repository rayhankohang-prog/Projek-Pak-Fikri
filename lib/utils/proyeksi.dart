// Proyeksi durasi program (dewasa). Dart murni, tanpa Flutter.
// Dipakai lewat Kalkulator.hitungProyeksi (helper.dart) dan proyeksi_program.dart.

// Pilihan durasi dalam minggu. 48 minggu (1 tahun) = 2 tahap x 6 bulan.
const Map<int, String> pilihanDurasi = {
  2: '2 minggu',
  4: '1 bulan',
  12: '3 bulan',
  24: '6 bulan',
  48: '1 tahun (2 tahap x 6 bulan)',
};

// Sumber: NHLBI Clinical Guidelines on Overweight and Obesity (1998):
// turun sekitar 10% berat awal dalam 6 bulan, lalu evaluasi dan jaga berat.
const int maksMingguTahap = 24;
const double batasTurunBerat = 0.10;

// Sumber: WHO, BMI dewasa di bawah 18,5 termasuk berat badan kurang.
const double bmiMinDiet = 18.5;

// Tidak ada pedoman formal yang setara untuk lama bulking.
// Ini batas konservatif buatan sendiri (batas atas BMI normal).
const double bmiMaksBulking = 24.9;

// Minggu yang dibutuhkan untuk mencapai target berat pada laju tertentu.
// Null bila target kosong, laju nol, atau target berlawanan arah dengan program.
// Dipakai bersama oleh kartu "Menuju target" dan kartu proyeksi supaya angkanya selalu sama.
int? mingguMenujuTarget({
  required double beratSekarang,
  required double targetBerat,
  required double kgPerMinggu,
}) {
  if (kgPerMinggu == 0) return null;
  final minggu = (targetBerat - beratSekarang) / kgPerMinggu;
  return minggu > 0 ? minggu.ceil() : null;
}

class HasilProyeksi {
  final int minggu; // minggu yang benar-benar dihitung
  final double perubahanKg;
  final double beratAkhir;
  final double bmiAkhir;
  final int? mingguKeTarget; // null bila target kosong atau berlawanan arah
  final List<String> peringatan;

  const HasilProyeksi({
    required this.minggu,
    required this.perubahanKg,
    required this.beratAkhir,
    required this.bmiAkhir,
    required this.peringatan,
    this.mingguKeTarget,
  });
}

HasilProyeksi proyeksikan({
  required double beratSekarang,
  required double tinggiCm,
  required String program,
  required double kgPerMinggu,
  required int minggu,
  double? targetBerat,
}) {
  final m2 = (tinggiCm / 100) * (tinggiCm / 100);
  final peringatan = <String>[];

  // Pertahankan: tidak ada proyeksi perubahan
  if (program == 'Pertahankan') {
    return HasilProyeksi(
      minggu: 0,
      perubahanKg: 0,
      beratAkhir: beratSekarang,
      bmiAkhir: beratSekarang / m2,
      peringatan: peringatan,
    );
  }

  var efektif = minggu > maksMingguTahap ? maksMingguTahap : minggu;

  // Potong proyeksi sebelum BMI melewati batas
  final diet = program == 'Diet';
  final batasBerat = (diet ? bmiMinDiet : bmiMaksBulking) * m2;
  final ruang = diet ? beratSekarang - batasBerat : batasBerat - beratSekarang;
  final laju = kgPerMinggu.abs();
  if (laju > 0 && laju * efektif > ruang) {
    efektif = ruang <= 0 ? 0 : (ruang / laju).floor();
    if (efektif == 0) {
      // BMI sudah di batas atau sangat dekat dengannya, jadi tidak ada ruang untuk program
      peringatan.add(diet
          ? 'Program diet tidak disarankan karena BMI kamu sudah berada di batas bawah normal (18,5) atau sangat dekat dengannya.'
          : 'Program bulking tidak disarankan karena BMI kamu sudah berada di batas atas normal (24,9) atau sangat dekat dengannya.');
    } else {
      peringatan.add(diet
          ? 'Proyeksi dipotong di minggu ke-$efektif agar BMI tidak turun di bawah 18,5.'
          : 'Proyeksi dipotong di minggu ke-$efektif agar BMI tidak melewati 24,9.');
    }
  }

  final perubahan = kgPerMinggu * efektif;
  final akhir = beratSekarang + perubahan;

  if (diet && -perubahan > beratSekarang * batasTurunBerat) {
    peringatan.add(
        'Penurunan lebih dari 10% berat awal dalam satu tahap. Pertimbangkan durasi lebih pendek atau konsultasi.');
  }

  int? keTarget;
  if (targetBerat != null) {
    final bmiTarget = targetBerat / m2;
    // Toleransi kecil agar angka tepat di batas tidak dianggap lewat
    if (bmiTarget < bmiMinDiet - 0.001 || bmiTarget > bmiMaksBulking + 0.001) {
      peringatan.add('Target berat membuat BMI di luar rentang 18,5 - 24,9.');
    }
    keTarget = mingguMenujuTarget(
      beratSekarang: beratSekarang,
      targetBerat: targetBerat,
      kgPerMinggu: kgPerMinggu,
    );
  }

  return HasilProyeksi(
    minggu: efektif,
    perubahanKg: perubahan,
    beratAkhir: akhir,
    bmiAkhir: akhir / m2,
    mingguKeTarget: keTarget,
    peringatan: peringatan,
  );
}

// Minggu ke berapa sejak program dimulai (hari pertama = minggu ke-1)
int mingguBerjalan(DateTime mulai, DateTime sekarang) {
  final hari = DateTime.utc(sekarang.year, sekarang.month, sekarang.day)
      .difference(DateTime.utc(mulai.year, mulai.month, mulai.day))
      .inDays;
  return hari < 0 ? 1 : hari ~/ 7 + 1;
}

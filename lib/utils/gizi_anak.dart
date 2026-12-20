import 'dart:math' as math;
import '../data/who2007_bmi.dart';

class StatusAnak {
  final double bmi;
  final double zscore;
  final String kategori;
  const StatusAnak({
    required this.bmi,
    required this.zscore,
    required this.kategori,
  });
}

// Penilaian status gizi anak usia lebih dari 5 sampai 18 tahun memakai
// IMT menurut umur (IMT/U), sesuai Permenkes No. 2 Tahun 2020 yang
// mengacu pada WHO Reference 2007.
class GiziAnak {
  // Sampai 60 bulan = balita (belum didukung). 216 bulan (18 tahun) = dewasa.
  static const int batasBalitaBulan = 60;
  static const int batasDewasaBulan = 216;

  static bool didukung(int bulan) =>
      bulan > batasBalitaBulan && bulan < batasDewasaBulan;

  // Usia dalam bulan penuh pada tanggal tertentu
  static int hitungUsiaBulan(DateTime lahir, DateTime pada) {
    var bulan = (pada.year - lahir.year) * 12 + (pada.month - lahir.month);
    if (pada.day < lahir.day) bulan -= 1;
    return bulan < 0 ? 0 : bulan;
  }

  static String labelUsia(int bulan) => '${bulan ~/ 12} th ${bulan % 12} bln';

  // Parameter L, M, S untuk umur (bulan) dan jenis kelamin tertentu
  static List<double> _lms(String gender, int bulan) {
    final tabel = gender == 'Laki-laki' ? lmsLakiLaki : lmsPerempuan;
    var b = bulan;
    if (b < umurAwalTabelBulan) b = umurAwalTabelBulan;
    if (b > umurAkhirTabelBulan) b = umurAkhirTabelBulan;
    final i = (b - umurAwalTabelBulan) * 3;
    return [tabel[i], tabel[i + 1], tabel[i + 2]];
  }

  // Z-score IMT/U, dengan penyesuaian WHO untuk nilai di luar -3 dan +3 SD
  static double zscore(String gender, int bulan, double bmi) {
    final p = _lms(gender, bulan);
    final l = p[0];
    final m = p[1];
    final s = p[2];
    double z = (math.pow(bmi / m, l) - 1) / (s * l);
    if (z > 3) {
      final sd3 = m * math.pow(1 + l * s * 3, 1 / l);
      final sd2 = m * math.pow(1 + l * s * 2, 1 / l);
      z = 3 + (bmi - sd3) / (sd3 - sd2);
    } else if (z < -3) {
      final sd3 = m * math.pow(1 + l * s * -3, 1 / l);
      final sd2 = m * math.pow(1 + l * s * -2, 1 / l);
      z = -3 + (bmi - sd3) / (sd2 - sd3);
    }
    return z;
  }

  // IMT pada z-score tertentu (untuk menampilkan rentang normal)
  static double bmiPadaZ(String gender, int bulan, double z) {
    final p = _lms(gender, bulan);
    return p[1] * math.pow(1 + p[0] * p[2] * z, 1 / p[0]);
  }

  // Kategori status gizi IMT/U anak 5-18 tahun (Permenkes No. 2 Tahun 2020)
  static String kategori(double z) {
    if (z < -3) return 'Gizi buruk';
    if (z < -2) return 'Gizi kurang';
    if (z <= 1) return 'Gizi baik';
    if (z <= 2) return 'Gizi lebih';
    return 'Obesitas';
  }

  static StatusAnak nilai({
    required String gender,
    required int bulan,
    required double berat,
    required double tinggiCm,
  }) {
    final m = tinggiCm / 100;
    final bmi = berat / (m * m);
    final z = zscore(gender, bulan, bmi);
    return StatusAnak(bmi: bmi, zscore: z, kategori: kategori(z));
  }

  // Rentang IMT normal (-2 SD sampai +1 SD): [bawah, atas]
  static List<double> rentangImtNormal(String gender, int bulan) {
    return [bmiPadaZ(gender, bulan, -2), bmiPadaZ(gender, bulan, 1)];
  }
}

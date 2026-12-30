import 'package:flutter/material.dart';
import 'proyeksi.dart';

class HasilProgram {
  final int target;
  final int penyesuaian;
  final double kgPerMinggu;
  final List<String> peringatan;

  const HasilProgram({
    required this.target,
    required this.penyesuaian,
    required this.kgPerMinggu,
    required this.peringatan,
  });
}

class Kalkulator {
  static const List<String> daftarProgram = ['Pertahankan', 'Diet', 'Bulking'];

  // Selisih kalori per hari untuk tiap intensitas program
  static const Map<String, int> selisihIntensitas = {
    'Ringan': 250,
    'Sedang': 500,
  };

  // BMI = berat (kg) / (tinggi dalam meter)^2
  static double hitungBmi(double beratKg, double tinggiCm) {
    final m = tinggiCm / 100;
    return beratKg / (m * m);
  }

  static String kategori(double bmi) {
    if (bmi < 18.5) return 'Kurus';
    if (bmi < 25) return 'Normal';
    if (bmi < 30) return 'Gemuk';
    return 'Obesitas';
  }

  static const Map<String, double> faktorAktivitas = {
    'Sangat ringan': 1.2,
    'Ringan': 1.375,
    'Sedang': 1.55,
    'Berat': 1.725,
  };

  // Persamaan Mifflin-St Jeor
  static double hitungBmr({
    required String gender,
    required double berat,
    required double tinggi,
    required int usia,
  }) {
    final dasar = (10 * berat) + (6.25 * tinggi) - (5 * usia);
    return gender == 'Laki-laki' ? dasar + 5 : dasar - 161;
  }

  // Kalori harian = BMR x faktor aktivitas
  static int hitungKalori({
    required String gender,
    required double berat,
    required double tinggi,
    required int usia,
    required String aktivitas,
  }) {
    final bmr = hitungBmr(gender: gender, berat: berat, tinggi: tinggi, usia: usia);
    final faktor = faktorAktivitas[aktivitas] ?? 1.2;
    return (bmr * faktor).round();
  }

  // Rentang berat badan dengan BMI 18,5 sampai 24,9 (hasil: [minimum, maksimum])
  static List<double> rentangBeratSehat(double tinggiCm) {
    final m = tinggiCm / 100;
    return [18.5 * m * m, 24.9 * m * m];
  }

  // Proyeksi berat untuk durasi program (rumus dan batas aman di proyeksi.dart)
  static HasilProyeksi hitungProyeksi({
    required double beratSekarang,
    required double tinggiCm,
    required String program,
    required double kgPerMinggu,
    required int minggu,
    double? targetBerat,
  }) =>
      proyeksikan(
        beratSekarang: beratSekarang,
        tinggiCm: tinggiCm,
        program: program,
        kgPerMinggu: kgPerMinggu,
        minggu: minggu,
        targetBerat: targetBerat,
      );

  // Target kalori sesuai program, lengkap dengan batas aman
  static HasilProgram hitungProgram({
    required int kaloriHarian,
    required double bmr,
    required double bmi,
    required String program,
    required String intensitas,
  }) {
    final peringatan = <String>[];
    final selisih = selisihIntensitas[intensitas] ?? 250;

    var penyesuaian = 0;
    if (program == 'Diet') penyesuaian = -selisih;
    if (program == 'Bulking') penyesuaian = selisih;

    var target = kaloriHarian + penyesuaian;

    // Batas aman 1: target diet tidak boleh di bawah BMR
    final lantai = bmr.round();
    if (program == 'Diet' && target < lantai) {
      target = lantai;
      penyesuaian = target - kaloriHarian;
      peringatan.add(
        'Target dinaikkan menjadi $lantai kkal (setara BMR) agar asupan tidak terlalu rendah.',
      );
    }

    // Batas aman 2: program tidak cocok dengan kategori BMI
    if (program == 'Diet' && bmi < 18.5) {
      peringatan.add(
        'BMI kamu termasuk kurus. Program diet tidak disarankan, sebaiknya konsultasikan ke tenaga kesehatan.',
      );
    }
    if (program == 'Bulking' && bmi >= 30) {
      peringatan.add(
        'BMI kamu termasuk obesitas. Program bulking tidak disarankan, sebaiknya konsultasikan ke tenaga kesehatan.',
      );
    } else if (program == 'Bulking' && bmi >= 25) {
      peringatan.add(
        'BMI kamu di atas normal. Surplus kalori dapat menambah berat badan berlebih, pertimbangkan konsultasi ke ahli gizi.',
      );
    }

    // Perkiraan perubahan berat per minggu (1 kg lemak ≈ 7.700 kkal)
    final kg = penyesuaian * 7 / 7700;

    // Batas aman 3: laju perubahan berat
    if (kg.abs() > 1) {
      peringatan.add(
        'Perubahan berat lebih dari 1 kg per minggu tidak disarankan. Pilih intensitas yang lebih ringan.',
      );
    }

    return HasilProgram(
      target: target,
      penyesuaian: penyesuaian,
      kgPerMinggu: kg,
      peringatan: peringatan,
    );
  }
}

double? keAngka(String s) => double.tryParse(s.trim().replaceAll(',', '.'));

String fmt1(double v) => v.toStringAsFixed(1).replaceAll('.', ',');

// Z-score dengan tanda: +0,25 / -1,20 / 0,00
String fmtZ(double z) {
  if (z.abs() < 0.005) return '0,00';
  final t = z.toStringAsFixed(2).replaceAll('.', ',');
  return z > 0 ? '+$t' : t;
}

// Untuk mengisi kolom input: 170 tetap 170, 170.5 menjadi 170,5
String fmtInput(double v) {
  if (v == v.roundToDouble()) return v.toInt().toString();
  return v.toString().replaceAll('.', ',');
}

// Pemisah ribuan gaya Indonesia: 2585 menjadi 2.585
String fmtInt(int v) {
  final s = v.abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return v < 0 ? '-$b' : b.toString();
}

String formatTanggal(DateTime d) {
  final dd = d.day.toString().padLeft(2, '0');
  final mm = d.month.toString().padLeft(2, '0');
  return '$dd/$mm/${d.year}';
}

// Kebalikan formatTanggal: "05/03/2026" menjadi DateTime (null bila tidak valid)
DateTime? parseTanggal(String s) {
  final p = s.split('/');
  if (p.length != 3) return null;
  final d = int.tryParse(p[0]);
  final m = int.tryParse(p[1]);
  final y = int.tryParse(p[2]);
  if (d == null || m == null || y == null) return null;
  return DateTime(y, m, d);
}

const List<String> _namaBulanSingkat = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

// "5 Mar" untuk sumbu grafik, atau teks asli bila tanggal tidak terbaca
String tanggalSingkat(String s) {
  final d = parseTanggal(s);
  if (d == null) return s;
  return '${d.day} ${_namaBulanSingkat[d.month - 1]}';
}

String inisial(String nama) {
  final n = nama.trim();
  return n.isEmpty ? '?' : n[0].toUpperCase();
}

Color warnaKategori(String k) {
  switch (k) {
    case 'Gizi buruk':
      return const Color(0xFFB91C1C);
    case 'Gizi kurang':
      return const Color(0xFFF59E0B);
    case 'Gizi baik':
      return const Color(0xFF16A34A);
    case 'Gizi lebih':
      return const Color(0xFFEA580C);
    case 'Kurus':
      return const Color(0xFFF59E0B);
    case 'Normal':
      return const Color(0xFF16A34A);
    case 'Gemuk':
      return const Color(0xFFEA580C);
    default:
      return const Color(0xFFDC2626);
  }
}

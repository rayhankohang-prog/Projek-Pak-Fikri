import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:perhitungan_bmi/chat/info_makanan.dart';
import 'package:perhitungan_bmi/chat/mesin_chat.dart';
import 'package:perhitungan_bmi/chat/susun_menu.dart';
import 'package:perhitungan_bmi/data/tkpi_pangan.dart';
import 'package:perhitungan_bmi/models/catatan.dart';
import 'package:perhitungan_bmi/models/profil.dart';
import 'package:perhitungan_bmi/utils/gizi_anak.dart';
import 'package:perhitungan_bmi/utils/helper.dart';
import 'package:perhitungan_bmi/utils/proyeksi.dart';

void main() {
  test('BMI 70 kg / 170 cm = 24,2 (Normal)', () {
    final bmi = Kalkulator.hitungBmi(70, 170);
    expect(bmi, closeTo(24.22, 0.01));
    expect(Kalkulator.kategori(bmi), 'Normal');
  });

  test('Batas kategori BMI', () {
    expect(Kalkulator.kategori(18.4), 'Kurus');
    expect(Kalkulator.kategori(18.5), 'Normal');
    expect(Kalkulator.kategori(24.95), 'Normal');
    expect(Kalkulator.kategori(25), 'Gemuk');
    expect(Kalkulator.kategori(29.9), 'Gemuk');
    expect(Kalkulator.kategori(30), 'Obesitas');
  });

  test('BMR dan kalori laki-laki 20 th, 70 kg, 170 cm, aktivitas sedang', () {
    final bmr = Kalkulator.hitungBmr(
      gender: 'Laki-laki',
      berat: 70,
      tinggi: 170,
      usia: 20,
    );
    expect(bmr, closeTo(1667.5, 0.01));
    final k = Kalkulator.hitungKalori(
      gender: 'Laki-laki',
      berat: 70,
      tinggi: 170,
      usia: 20,
      aktivitas: 'Sedang',
    );
    expect(k, 2585);
  });

  test('Program bulking sedang: +500 kkal, sekitar 0,45 kg per minggu', () {
    final h = Kalkulator.hitungProgram(
      kaloriHarian: 2585,
      bmr: 1667.5,
      bmi: 24.2,
      program: 'Bulking',
      intensitas: 'Sedang',
    );
    expect(h.target, 3085);
    expect(h.kgPerMinggu, closeTo(0.4545, 0.001));
    expect(h.peringatan, isEmpty);
  });

  test('Program diet ringan: -250 kkal', () {
    final h = Kalkulator.hitungProgram(
      kaloriHarian: 2585,
      bmr: 1667.5,
      bmi: 27,
      program: 'Diet',
      intensitas: 'Ringan',
    );
    expect(h.target, 2335);
    expect(h.kgPerMinggu, closeTo(-0.227, 0.001));
  });

  test('Batas aman: target diet tidak di bawah BMR', () {
    final h = Kalkulator.hitungProgram(
      kaloriHarian: 1500,
      bmr: 1400,
      bmi: 27,
      program: 'Diet',
      intensitas: 'Sedang',
    );
    expect(h.target, 1400);
    expect(h.peringatan, isNotEmpty);
  });

  test('Batas aman: diet saat BMI kurus dan bulking saat obesitas diberi peringatan', () {
    final diet = Kalkulator.hitungProgram(
      kaloriHarian: 2000,
      bmr: 1500,
      bmi: 17,
      program: 'Diet',
      intensitas: 'Ringan',
    );
    expect(diet.peringatan, isNotEmpty);
    final bulking = Kalkulator.hitungProgram(
      kaloriHarian: 2500,
      bmr: 1800,
      bmi: 32,
      program: 'Bulking',
      intensitas: 'Ringan',
    );
    expect(bulking.peringatan, isNotEmpty);
  });

  // ---------- Proyeksi durasi program (tinggi 170 cm)
  group('Proyeksi program', () {
    test('Diet biasa', () {
      final h = Kalkulator.hitungProyeksi(
          beratSekarang: 80, tinggiCm: 170, program: 'Diet', kgPerMinggu: -5 / 11, minggu: 12);
      expect(h.minggu, 12);
      expect(h.beratAkhir, closeTo(74.55, 0.01));
      expect(h.bmiAkhir, closeTo(25.79, 0.01));
      expect(h.peringatan, isEmpty);
    });

    test('Diet dipotong di BMI 18,5', () {
      final h = Kalkulator.hitungProyeksi(
          beratSekarang: 56, tinggiCm: 170, program: 'Diet', kgPerMinggu: -5 / 11, minggu: 12);
      expect(h.minggu, 5);
      expect(h.bmiAkhir >= 18.5, true);
      expect(h.peringatan, isNotEmpty);
    });

    test('Bulking dipotong di BMI 24,9', () {
      final h = Kalkulator.hitungProyeksi(
          beratSekarang: 70, tinggiCm: 170, program: 'Bulking', kgPerMinggu: 5 / 11, minggu: 12);
      expect(h.minggu, 4);
      expect(h.bmiAkhir <= 24.9, true);
      expect(h.peringatan, isNotEmpty);
    });

    test('48 minggu hanya dihitung 24 minggu', () {
      final h = Kalkulator.hitungProyeksi(
          beratSekarang: 90, tinggiCm: 170, program: 'Diet', kgPerMinggu: -5 / 22, minggu: 48);
      expect(h.minggu, 24);
      expect(h.perubahanKg, closeTo(-5.45, 0.01));
    });

    test('BMI sudah di batas: pesan jelas, bukan "minggu ke-0"', () {
      final diet = Kalkulator.hitungProyeksi(
          beratSekarang: 53, tinggiCm: 170, program: 'Diet', kgPerMinggu: -5 / 11, minggu: 12);
      expect(diet.minggu, 0);
      expect(diet.peringatan.any((w) => w.contains('tidak disarankan')), true);
      expect(diet.peringatan.any((w) => w.contains('minggu ke-0')), false);
      final bulking = Kalkulator.hitungProyeksi(
          beratSekarang: 73, tinggiCm: 170, program: 'Bulking', kgPerMinggu: 5 / 11, minggu: 12);
      expect(bulking.minggu, 0);
      expect(bulking.peringatan.any((w) => w.contains('tidak disarankan')), true);
    });

    test('Minggu menuju target: satu sumber hitungan', () {
      expect(mingguMenujuTarget(beratSekarang: 80, targetBerat: 75, kgPerMinggu: -0.5), 10);
      expect(mingguMenujuTarget(beratSekarang: 60, targetBerat: 62, kgPerMinggu: 0.45), 5);
      // berlawanan arah atau laju nol -> null
      expect(mingguMenujuTarget(beratSekarang: 80, targetBerat: 85, kgPerMinggu: -0.5), isNull);
      expect(mingguMenujuTarget(beratSekarang: 80, targetBerat: 75, kgPerMinggu: 0), isNull);
      // proyeksi memakai angka yang sama
      final h = Kalkulator.hitungProyeksi(
          beratSekarang: 80, tinggiCm: 170, program: 'Diet', kgPerMinggu: -0.5, minggu: 12, targetBerat: 75);
      expect(h.mingguKeTarget, 10);
    });

    test('Pertahankan tanpa proyeksi', () {
      final h = Kalkulator.hitungProyeksi(
          beratSekarang: 70, tinggiCm: 170, program: 'Pertahankan', kgPerMinggu: 0, minggu: 12);
      expect(h.minggu, 0);
      expect(h.perubahanKg, 0);
      expect(h.peringatan, isEmpty);
    });
  });

  test('Format angka', () {
    expect(fmtInt(2585), '2.585');
    expect(fmtInt(999), '999');
    expect(fmtInt(1234567), '1.234.567');
    expect(fmt1(24.22), '24,2');
    expect(fmtInput(170), '170');
    expect(fmtInput(170.5), '170,5');
  });

  // ---------- Mode anak (IMT menurut umur, WHO Reference 2007 / Permenkes 2/2020)
  group('Status gizi anak', () {
    test('Cocok dengan contoh resmi WHO anthroplus', () {
      // laki-laki 100 bulan, BMI 30  -> z 5,03
      expect(GiziAnak.zscore('Laki-laki', 100, 30.0), closeTo(5.03, 0.01));
      // perempuan 110 bulan, BMI 49,38272 -> z 7,37
      expect(GiziAnak.zscore('Perempuan', 110, 49.38272), closeTo(7.37, 0.01));
    });

    test('Cocok dengan tabel Permenkes (laki-laki 5 th 1 bln)', () {
      expect(GiziAnak.bmiPadaZ('Laki-laki', 61, -2), closeTo(13.0, 0.05));
      expect(GiziAnak.bmiPadaZ('Laki-laki', 61, 1), closeTo(16.6, 0.05));
      expect(GiziAnak.bmiPadaZ('Laki-laki', 61, 2), closeTo(18.3, 0.05));
    });

    test('Z-score dan kebalikannya konsisten', () {
      final bmi = GiziAnak.bmiPadaZ('Perempuan', 120, 1);
      expect(GiziAnak.zscore('Perempuan', 120, bmi), closeTo(1, 0.0001));
      final r = GiziAnak.rentangImtNormal('Perempuan', 120);
      expect(r[0], closeTo(13.47, 0.01));
      expect(r[1], closeTo(19.03, 0.01));
    });

    test('Kategori IMT/U sesuai ambang Permenkes', () {
      expect(GiziAnak.kategori(-3.1), 'Gizi buruk');
      expect(GiziAnak.kategori(-3), 'Gizi kurang');
      expect(GiziAnak.kategori(-2.1), 'Gizi kurang');
      expect(GiziAnak.kategori(-2), 'Gizi baik');
      expect(GiziAnak.kategori(1), 'Gizi baik');
      expect(GiziAnak.kategori(1.01), 'Gizi lebih');
      expect(GiziAnak.kategori(2), 'Gizi lebih');
      expect(GiziAnak.kategori(2.01), 'Obesitas');
    });

    test('Penilaian lengkap', () {
      final a = GiziAnak.nilai(
        gender: 'Perempuan',
        bulan: 150,
        berat: 50,
        tinggiCm: 150,
      );
      expect(a.zscore, closeTo(1.25, 0.01));
      expect(a.kategori, 'Gizi lebih');

      final b = GiziAnak.nilai(
        gender: 'Laki-laki',
        bulan: 200,
        berat: 52.02,
        tinggiCm: 170,
      );
      expect(b.zscore, closeTo(-1.31, 0.02));
      expect(b.kategori, 'Gizi baik');
    });

    test('Usia dalam bulan dan batas dukungan', () {
      expect(GiziAnak.hitungUsiaBulan(DateTime(2015, 3, 15), DateTime(2026, 12, 18)), 141);
      expect(GiziAnak.hitungUsiaBulan(DateTime(2015, 12, 20), DateTime(2026, 12, 18)), 131);
      expect(GiziAnak.didukung(60), false); // balita
      expect(GiziAnak.didukung(61), true);
      expect(GiziAnak.didukung(215), true);
      expect(GiziAnak.didukung(216), false); // dewasa
    });
  });

  // ---------- Data pangan, penyusun menu, dan asisten gizi
  group('Data pangan TKPI', () {
    Pangan ambil(String kode) => daftarPangan.firstWhere((x) => x.kode == kode);

    test('Nilai kunci cocok dengan TKPI', () {
      expect(ambil('HR002').kkal, 154); // telur ayam ras, segar
      expect(ambil('CP077').kkal, 201); // tempe kedelai murni, mentah
      expect(ambil('GR053').protein, 17); // ikan patin, segar
      expect(ambil('AP024').kkal, 248); // roti putih
      expect(ambil('AP001').kkalUntuk(150), closeTo(270, 0.01)); // nasi 150 g
    });

    test('Kode unik dan nilai wajar', () {
      final kode = daftarPangan.map((p) => p.kode).toSet();
      expect(kode.length, daftarPangan.length);
      for (final p in daftarPangan) {
        expect(p.kkal, greaterThan(0));
        expect(p.porsi, lessThanOrEqualTo(p.maks));
      }
    });
  });

  group('Penyusun menu', () {
    test('Total kalori mendekati target', () {
      for (final target in [1500.0, 2000.0, 2500.0]) {
        for (var seed = 0; seed < 30; seed++) {
          final m = SusunMenu.harian(target, math.Random(seed));
          expect(m.sesi.length, 5);
          expect(m.kkal / target, inInclusiveRange(0.88, 1.08));
        }
      }
    });

    test('Menu anak tanpa angka kalori atau gram', () {
      final t = SusunMenu.teksAnak(math.Random(1));
      expect(t.contains('kkal'), false);
      expect(RegExp(r'\d').hasMatch(t), false);
    });
  });

  group('Asisten gizi (berbasis aturan)', () {
    final dewasa = Profil(
      id: 1,
      nama: 'Uji',
      gender: 'Laki-laki',
      usia: 25,
      tinggi: 170,
      aktivitas: 'Sedang',
    );
    final catatanDewasa = Catatan(
      profilId: 1,
      tanggal: '01/01/2026',
      berat: 70,
      tinggi: 170,
      usia: 25,
      gender: 'Laki-laki',
      aktivitas: 'Sedang',
      bmi: 24.2,
      kategori: 'Normal',
      bmr: 1668,
      kalori: 2585,
    );
    final anak = Profil(
      id: 2,
      nama: 'Anak',
      gender: 'Perempuan',
      usia: 10,
      tinggi: 140,
      aktivitas: 'Ringan',
      tanggalLahir: DateTime.now().subtract(const Duration(days: 3680)),
    );

    MesinAturan mesin() => MesinAturan(acak: math.Random(3));

    test('Menu dewasa memuat kalori dan sesi makan', () async {
      final r = await mesin().jawab(
        'Ide menu sehari',
        KonteksChat(profil: dewasa, terbaru: catatanDewasa),
      );
      expect(r.teks.contains('Sarapan'), true);
      expect(r.teks.contains('kkal'), true);
    });

    test('Tanpa data, asisten meminta data dulu', () async {
      final r = await mesin().jawab('menu', KonteksChat(profil: dewasa, terbaru: null));
      expect(r.teks.contains('menu Hitung'), true);
    });

    test('Pertanyaan medis diarahkan ke tenaga kesehatan', () async {
      final r = await mesin().jawab(
        'obat untuk diabetes',
        KonteksChat(profil: dewasa, terbaru: catatanDewasa),
      );
      expect(r.teks.contains('dokter'), true);
    });

    test('Anak: diet diarahkan ke tenaga kesehatan tanpa target kalori', () async {
      expect(anak.anak, true);
      final r = await mesin().jawab('mau diet', KonteksChat(profil: anak, terbaru: null));
      expect(r.teks.contains('puskesmas'), true);
      expect(r.teks.contains('kkal'), false);
    });

    test('Anak: menu tidak memuat kalori', () async {
      final r = await mesin().jawab('Contoh menu anak', KonteksChat(profil: anak, terbaru: null));
      expect(r.teks.contains('kkal'), false);
    });

    test('Diet saat BMI kurus diberi peringatan', () async {
      final kurus = Profil(
        id: 3,
        nama: 'Uji',
        gender: 'Laki-laki',
        usia: 25,
        tinggi: 170,
        aktivitas: 'Sedang',
        program: 'Diet',
      );
      final c = Catatan(
        profilId: 3,
        tanggal: '01/01/2026',
        berat: 48,
        tinggi: 170,
        usia: 25,
        gender: 'Laki-laki',
        aktivitas: 'Sedang',
        bmi: 16.6,
        kategori: 'Kurus',
        bmr: 1300,
        kalori: 2000,
      );
      final r = await mesin().jawab('tips diet aman', KonteksChat(profil: kurus, terbaru: c));
      expect(r.teks.contains('tidak disarankan'), true);
    });
  });

  group('Kalori makanan jadi', () {
    String? tanya(String t, {bool anak = false}) => jawabInfoMakanan(t, anak: anak);

    test('Ayam geprek dan dimsum bisa dijawab', () {
      expect(tanya('kalori ayam geprek berapa bos'), contains('300-400 kkal'));
      expect(tanya('kalori dimsum'), contains('50 kkal'));
      expect(tanya('dimsum berapa bos'), contains('50 kkal'));
    });

    test('Jumlah dan berat ikut dihitung', () {
      expect(tanya('kalori 5 dimsum'), contains('250 kkal'));
      expect(tanya('kalori rendang 150 gram'), contains('290 kkal'));
    });

    test('Nasi goreng tidak terbaca sebagai nasi putih', () {
      final r = tanya('kalori nasi goreng')!;
      expect(r, contains('Nasi goreng'));
      expect(r.contains('Nasi putih'), false);
    });

    test('Dua makanan sekaligus', () {
      final r = tanya('kalori ayam geprek sama nasi putih')!;
      expect(r, contains('Ayam geprek'));
      expect(r, contains('Nasi putih'));
    });

    test('Bahan dasar tetap dari TKPI, yang belum ada tetap jujur', () {
      expect(tanya('kalori tempe'), contains('201 kkal'));
      expect(tanya('kalori tempe goreng'), contains('350 kkal'));
      expect(tanya('kalori telur goreng'), contains('belum ada'));
      expect(tanya('kalori croissant'), contains('belum ada'));
    });

    test('Mode anak tanpa angka, dan bukan pertanyaan gizi dilewati', () {
      expect(tanya('kalori dimsum', anak: true)!.contains('kkal'), false);
      expect(tanya('ide menu sehari'), isNull);
      expect(tanya('target kalori saya'), isNull);
    });
  });

  test('Lanjutan goreng/kukus dipahami tanpa internet', () async {
    final m = MesinAturan();
    final k = KonteksChat(
        profil: Profil(id: 9, nama: 'Uji', gender: 'Laki-laki', usia: 20, tinggi: 170, aktivitas: 'Sedang'),
        terbaru: null);
    await m.jawab('berapa kalori dimsum?', k);
    final r = await m.jawab('apakah sama jika disteam/goreng?', k);
    expect(r.teks.contains('Tidak sama'), true);
  });

  group('Tanggal dan urutan catatan', () {
    test('parseTanggal membaca dd/MM/yyyy', () {
      expect(parseTanggal('05/03/2026'), DateTime(2026, 3, 5));
      expect(parseTanggal('31/12/2025'), DateTime(2025, 12, 31));
    });

    test('parseTanggal menolak teks yang tidak valid', () {
      expect(parseTanggal(''), isNull);
      expect(parseTanggal('2026-03-05'), isNull);
      expect(parseTanggal('aa/bb/cccc'), isNull);
    });

    test('formatTanggal dan parseTanggal saling berkebalikan', () {
      final d = DateTime(2026, 7, 9);
      expect(parseTanggal(formatTanggal(d)), d);
    });

    test('tanggalSingkat untuk sumbu grafik', () {
      expect(tanggalSingkat('05/03/2026'), '5 Mar');
      expect(tanggalSingkat('20/12/2026'), '20 Des');
      expect(tanggalSingkat('bukan tanggal'), 'bukan tanggal');
    });
  });
}

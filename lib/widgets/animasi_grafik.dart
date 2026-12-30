import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

// =====================================================================
// animasi_grafik.dart
// FUNGSI : Dasar animasi semua grafik, disamakan dengan Latihan 7.2
//          (segmented_donut_chart.dart & grafik_bulanan.dart):
//          - Isi tumbuh dari 0 ke target, durasi 1200 ms, easeOutCubic.
//          - Angka count-up, lencana (badge) fade-in + membesar easeOutBack
//            setelah 25% progres.
//          - Ketuk titik/segmen: yang dipilih menebal 19%, lainnya meredup
//            55%, lalu muncul lencana nominal di atasnya (260 ms).
//          - Putar ulang saat menu dibuka lagi (PemicuGrafik) atau data berubah.
//          - Menghormati pengaturan "kurangi animasi" milik sistem.
// DIPAKAI: grafik_tren.dart, kurva_pertumbuhan.dart, cincin_kalori.dart,
//          skala_gauge.dart, angka_naik.dart, home_shell.dart
// =====================================================================

// ---------------------------------------------------------------------
// PemicuGrafik: penanda "putar ulang animasi". HomeShell menaikkan nilainya
// setiap pengguna berpindah menu, karena semua halaman tetap hidup di
// IndexedStack dan animasi tidak akan mulai lagi dengan sendirinya.
// ---------------------------------------------------------------------
class PemicuGrafik {
  PemicuGrafik._();

  static final ValueNotifier<int> nilai = ValueNotifier<int>(0);

  static void putarUlang() => nilai.value = nilai.value + 1;
}

// Angka-angka animasi yang dibagi bersama semua grafik.
class AnimasiGrafik {
  AnimasiGrafik._();

  static const Duration durasi = Duration(milliseconds: 1200);
  static const Curve kurva = Curves.easeOutCubic;
  static const Duration durasiPilih = Duration(milliseconds: 260);
  static const double tebalPilih = 0.19; // segmen terpilih menebal 19%
  static const double redupPilih = 0.55; // yang lain meredup 55%

  static const Color kuning = Color(0xFFFFC53D);
  static const Color kuningMuda = Color(0xFFF7D98B);
  static const Color teksKuning = Color(0xFF171717);

  static double lerp(double a, double b, double t) => a + (b - a) * t;

  // Kemunculan lencana: mulai di 25% progres, penuh di 55% progres.
  static double kLencana(double p) =>
      ((p - 0.25) / 0.3).clamp(0.0, 1.0).toDouble();
}

// Pilihan: indeks sebelumnya (lama) & sekarang (baru), -1 = tidak ada.
// Dipakai untuk menganimasikan peralihan sorotan.
class PilihanGrafik {
  final int lama;
  final int baru;
  const PilihanGrafik(this.lama, this.baru);
}

// ---------------------------------------------------------------------
// MasukGrafik: controller animasi isi 0 -> 1 (1200 ms, easeOutCubic).
// ---------------------------------------------------------------------
class MasukGrafik {
  final AnimationController kontrol;
  late final CurvedAnimation animasi;

  MasukGrafik(TickerProvider vsync)
      : kontrol = AnimationController(
          vsync: vsync,
          duration: AnimasiGrafik.durasi,
        ) {
    animasi = CurvedAnimation(parent: kontrol, curve: AnimasiGrafik.kurva);
  }

  bool get selesai => kontrol.value >= 1;

  // Mulai dari 0. Jika "kurangi animasi" aktif, langsung tampil penuh.
  void putar(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      kontrol.value = 1;
    } else {
      kontrol.forward(from: 0);
    }
  }

  void dispose() {
    animasi.dispose();
    kontrol.dispose();
  }
}

// ---------------------------------------------------------------------
// PilihGrafik: transisi pilih / batal pilih (260 ms).
// ---------------------------------------------------------------------
class PilihGrafik {
  final AnimationController kontrol;
  final ValueNotifier<PilihanGrafik> pilihan =
      ValueNotifier<PilihanGrafik>(const PilihanGrafik(-1, -1));

  PilihGrafik(TickerProvider vsync)
      : kontrol = AnimationController(
          vsync: vsync,
          duration: AnimasiGrafik.durasiPilih,
          value: 1,
        );

  // Pilih indeks [i]. Ketuk yang sama lagi atau area kosong (-1) = batal.
  void pilih(int i) {
    final sekarang = pilihan.value.baru;
    final baru = (i == -1 || i == sekarang) ? -1 : i;
    if (baru == sekarang) return;
    pilihan.value = PilihanGrafik(sekarang, baru);
    kontrol.forward(from: 0);
  }

  void reset() {
    pilihan.value = const PilihanGrafik(-1, -1);
  }

  void dispose() {
    kontrol.dispose();
    pilihan.dispose();
  }
}

// ---------------------------------------------------------------------
// LukisBantu: alat gambar yang dipakai bersama oleh painter grafik.
// ---------------------------------------------------------------------
class LukisBantu {
  LukisBantu._();

  static Color get garisBantu =>
      Palet.gelap ? Palet.tepi : const Color(0xFFCDD2DA);

  static Color get tepiLencana =>
      Palet.gelap ? Palet.tepi : const Color(0xFFD5D9E0);

  static TextPainter teks(
    String isi,
    double ukuran,
    Color warna, {
    FontWeight berat = FontWeight.w500,
  }) {
    return TextPainter(
      text: TextSpan(
        text: isi,
        style: GoogleFonts.plusJakartaSans(
          fontSize: ukuran,
          color: warna,
          fontWeight: berat,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
  }

  // Garis bantu putus-putus mendatar.
  static void garisPutusDatar(
    Canvas canvas,
    double x1,
    double x2,
    double y,
    Paint cat,
  ) {
    var x = x1;
    while (x < x2) {
      canvas.drawLine(Offset(x, y), Offset(math.min(x + 5, x2), y), cat);
      x += 9;
    }
  }

  // Garis bantu putus-putus tegak (y1 di atas, y2 di bawah).
  static void garisPutusTegak(
    Canvas canvas,
    double x,
    double y1,
    double y2,
    Paint cat,
  ) {
    var y = y1;
    while (y < y2) {
      canvas.drawLine(Offset(x, y), Offset(x, math.min(y + 5, y2)), cat);
      y += 9;
    }
  }

  static double jepit(double v, double bawah, double atas) {
    if (atas < bawah) return (bawah + atas) / 2;
    if (v < bawah) return bawah;
    if (v > atas) return atas;
    return v;
  }

  // Lencana putih bergaris tipis (fade-in + membesar easeOutBack).
  // [pusat] dijaga tetap di dalam [batas].
  static void lencana(
    Canvas canvas,
    Rect batas,
    String isi,
    Offset pusat,
    double k,
  ) {
    if (k <= 0) return;
    final tp = teks(isi, 11, Palet.teks, berat: FontWeight.w800);
    final lebar = tp.width + 16;
    final tinggi = tp.height + 8;
    final skala = 0.6 + 0.4 * Curves.easeOutBack.transform(k);

    final cx = jepit(pusat.dx, batas.left + lebar / 2 + 2,
        batas.right - lebar / 2 - 2);
    final cy = jepit(pusat.dy, batas.top + tinggi / 2 + 2,
        batas.bottom - tinggi / 2 - 2);
    final posisi = Offset(cx, cy);

    // saveLayer kecil khusus lencana, supaya fade tidak mempengaruhi grafik.
    canvas.saveLayer(
      Rect.fromCenter(center: posisi, width: lebar + 12, height: tinggi + 12),
      Paint()..color = Colors.white.withValues(alpha: k),
    );
    canvas.translate(posisi.dx, posisi.dy);
    canvas.scale(skala);
    final kotak = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: lebar, height: tinggi),
      const Radius.circular(10),
    );
    canvas.drawRRect(kotak, Paint()..color = Palet.permukaan);
    canvas.drawRRect(
      kotak,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = tepiLencana,
    );
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
    canvas.restore();
    tp.dispose();
  }

  // Label kuning di garis rata-rata. Lebar kotak memakai teks akhir
  // ([isiAkhir]) agar tidak goyang saat angka naik.
  static void labelKuning(
    Canvas canvas,
    String isi,
    String isiAkhir,
    double xKiri,
    double y,
    double k,
  ) {
    if (k <= 0) return;
    final tp = teks(isi, 11, AnimasiGrafik.teksKuning, berat: FontWeight.w700);
    final tpAkhir =
        teks(isiAkhir, 11, AnimasiGrafik.teksKuning, berat: FontWeight.w700);
    final lebar = tpAkhir.width + 20;
    final tinggi = tp.height + 8;
    final pusat = Offset(xKiri + lebar / 2, y);
    final skala = 0.6 + 0.4 * Curves.easeOutBack.transform(k);

    canvas.saveLayer(
      Rect.fromCenter(center: pusat, width: lebar + 12, height: tinggi + 12),
      Paint()..color = Colors.white.withValues(alpha: k),
    );
    canvas.translate(pusat.dx, pusat.dy);
    canvas.scale(skala);
    final kotak = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: lebar, height: tinggi),
      const Radius.circular(8),
    );
    canvas.drawRRect(kotak, Paint()..color = AnimasiGrafik.kuningMuda);
    tp.paint(canvas, Offset(-lebar / 2 + 10, -tp.height / 2));
    canvas.restore();
    tp.dispose();
    tpAkhir.dispose();
  }
}

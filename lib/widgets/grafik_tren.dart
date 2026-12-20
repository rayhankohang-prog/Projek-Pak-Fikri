import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/catatan.dart';
import '../theme/app_theme.dart';
import '../utils/helper.dart';
import 'bento_card.dart';

// Grafik garis perkembangan berat badan atau BMI, digambar tanpa package tambahan.
// Catatan diurutkan dari yang paling lama ke terbaru.
class GrafikTren extends StatefulWidget {
  // Urutan bebas; widget ini yang mengurutkan menurut tanggal
  final List<Catatan> catatan;
  const GrafikTren({super.key, required this.catatan});

  @override
  State<GrafikTren> createState() => _GrafikTrenState();
}

class _GrafikTrenState extends State<GrafikTren> {
  bool _berat = true;

  List<Catatan> get _urut {
    final l = List<Catatan>.from(widget.catatan);
    l.sort((a, b) {
      final da = parseTanggal(a.tanggal);
      final db = parseTanggal(b.tanggal);
      if (da != null && db != null) {
        final c = da.compareTo(db);
        if (c != 0) return c;
      }
      return (a.id ?? 0).compareTo(b.id ?? 0);
    });
    // Grafik cukup memuat 12 catatan terakhir agar tetap terbaca
    return l.length > 12 ? l.sublist(l.length - 12) : l;
  }

  Widget _tombol(String teks, bool nilai) {
    final aktif = _berat == nilai;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _berat = nilai),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 7),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: aktif ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: aktif
                ? [
                    BoxShadow(
                      color: Colors.black.withAlpha(18),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Text(
            teks,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: aktif ? AppColors.primaryDark : Colors.black54,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = _urut;
    if (data.length < 2) return const SizedBox.shrink();
    final nilai = data.map((c) => _berat ? c.berat : c.bmi).toList();
    final label = data.map((c) => tanggalSingkat(c.tanggal)).toList();
    final anak = data.last.anak;

    return BentoCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Perkembangan',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                width: 150,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF2F1),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Row(
                  children: [
                    _tombol('Berat', true),
                    _tombol(anak ? 'IMT' : 'BMI', false),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 160,
            width: double.infinity,
            child: CustomPaint(
              painter: _LukisGrafik(
                nilai: nilai,
                label: label,
                satuan: _berat ? ' kg' : '',
                warna: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LukisGrafik extends CustomPainter {
  final List<double> nilai;
  final List<String> label;
  final String satuan;
  final Color warna;

  _LukisGrafik({
    required this.nilai,
    required this.label,
    required this.satuan,
    required this.warna,
  });

  void _teks(
    Canvas canvas,
    String t,
    Offset pos, {
    double ukuran = 10,
    Color warna = Colors.black54,
    FontWeight berat = FontWeight.w500,
    bool tengah = true,
    bool kanan = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: t,
        style: GoogleFonts.plusJakartaSans(
          fontSize: ukuran,
          color: warna,
          fontWeight: berat,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    var dx = pos.dx;
    if (tengah) dx -= tp.width / 2;
    if (kanan) dx -= tp.width;
    tp.paint(canvas, Offset(dx, pos.dy));
  }

  @override
  void paint(Canvas canvas, Size size) {
    const kiri = 8.0;
    const kanan = 8.0;
    const atas = 22.0;
    const bawah = 22.0;
    final lebar = size.width - kiri - kanan;
    final tinggi = size.height - atas - bawah;
    if (lebar <= 0 || tinggi <= 0 || nilai.length < 2) return;

    var minV = nilai.reduce((a, b) => a < b ? a : b);
    var maxV = nilai.reduce((a, b) => a > b ? a : b);
    var rentang = maxV - minV;
    if (rentang < 0.5) {
      // Semua nilai hampir sama: beri ruang agar garis tidak menempel di tepi
      minV -= 0.5;
      maxV += 0.5;
      rentang = maxV - minV;
    } else {
      minV -= rentang * 0.15;
      maxV += rentang * 0.15;
      rentang = maxV - minV;
    }

    Offset titik(int i) {
      final x = kiri + lebar * i / (nilai.length - 1);
      final y = atas + tinggi * (1 - (nilai[i] - minV) / rentang);
      return Offset(x, y);
    }

    // Garis bantu mendatar
    final garis = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;
    for (var i = 0; i < 3; i++) {
      final y = atas + tinggi * i / 2;
      canvas.drawLine(Offset(kiri, y), Offset(kiri + lebar, y), garis);
    }

    final titikList = [for (var i = 0; i < nilai.length; i++) titik(i)];

    // Isi di bawah garis
    final isi = Path()..moveTo(titikList.first.dx, atas + tinggi);
    for (final t in titikList) {
      isi.lineTo(t.dx, t.dy);
    }
    isi.lineTo(titikList.last.dx, atas + tinggi);
    isi.close();
    canvas.drawPath(
      isi,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [warna.withAlpha(60), warna.withAlpha(0)],
        ).createShader(Rect.fromLTWH(kiri, atas, lebar, tinggi)),
    );

    // Garis utama
    final jalur = Path()..moveTo(titikList.first.dx, titikList.first.dy);
    for (var i = 1; i < titikList.length; i++) {
      jalur.lineTo(titikList[i].dx, titikList[i].dy);
    }
    canvas.drawPath(
      jalur,
      Paint()
        ..color = warna
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Titik data
    for (var i = 0; i < titikList.length; i++) {
      final terakhir = i == titikList.length - 1;
      canvas.drawCircle(titikList[i], terakhir ? 6 : 4, Paint()..color = Colors.white);
      canvas.drawCircle(
        titikList[i],
        terakhir ? 4.2 : 2.8,
        Paint()..color = warna,
      );
    }

    // Nilai pertama dan terakhir
    _teks(
      canvas,
      '${fmt1(nilai.first)}$satuan',
      Offset(titikList.first.dx, titikList.first.dy - 18),
      tengah: false,
      warna: Colors.black54,
      berat: FontWeight.w700,
    );
    _teks(
      canvas,
      '${fmt1(nilai.last)}$satuan',
      Offset(titikList.last.dx, titikList.last.dy - 18),
      tengah: false,
      kanan: true,
      warna: warna,
      berat: FontWeight.w800,
      ukuran: 11,
    );

    // Tanggal: awal, tengah, dan akhir saja supaya tidak berdesakan
    final indeks = <int>{0, nilai.length ~/ 2, nilai.length - 1}.toList()..sort();
    for (final i in indeks) {
      final x = titikList[i].dx;
      final isAwal = i == 0;
      final isAkhir = i == nilai.length - 1;
      _teks(
        canvas,
        label[i],
        Offset(x, atas + tinggi + 8),
        tengah: !isAwal && !isAkhir,
        kanan: isAkhir && !isAwal,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LukisGrafik old) {
    return old.nilai != nilai || old.label != label || old.warna != warna || old.satuan != satuan;
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/who2007_bmi.dart';
import '../models/catatan.dart';
import '../theme/app_theme.dart';
import '../utils/gizi_anak.dart';
import '../utils/helper.dart';
import 'bento_card.dart';

// Kurva pertumbuhan IMT menurut umur (WHO Reference 2007), seperti grafik yang
// dipakai posyandu dan puskesmas. Garis -3 sampai +3 SD dihitung dari tabel LMS
// yang sama dengan penilaian z-score, lalu titik pengukuran anak digambar di atasnya.
class KurvaPertumbuhan extends StatelessWidget {
  final String gender;
  final List<Catatan> catatan;

  const KurvaPertumbuhan({
    super.key,
    required this.gender,
    required this.catatan,
  });

  List<_Titik> _titik() {
    final hasil = <_Titik>[];
    for (final c in catatan) {
      final b = c.usiaBulan;
      if (!c.anak || b == null) continue;
      hasil.add(_Titik(b, c.bmi, parseTanggal(c.tanggal)));
    }
    hasil.sort((a, b) {
      final c = a.bulan.compareTo(b.bulan);
      if (c != 0) return c;
      final da = a.tanggal;
      final db = b.tanggal;
      if (da != null && db != null) return da.compareTo(db);
      return 0;
    });
    return hasil;
  }

  Widget _legenda(Color warna, String teks) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: warna,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          teks,
          style: GoogleFonts.plusJakartaSans(fontSize: 11, color: Palet.redup),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final titik = _titik();
    if (titik.isEmpty) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    final terakhir = titik.last;
    final z = GiziAnak.zscore(gender, terakhir.bulan, terakhir.bmi);
    final kategori = GiziAnak.kategori(z);

    return BentoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.show_chart, size: 20, color: cs.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Kurva pertumbuhan',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            'IMT menurut umur · WHO Reference 2007',
            style: GoogleFonts.plusJakartaSans(fontSize: 11, color: Palet.redup),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 250,
            width: double.infinity,
            child: CustomPaint(
              painter: _LukisKurva(
                gender: gender,
                titik: titik,
                warnaGaris: cs.primary,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              _legenda(const Color(0xFFF59E0B), 'Gizi kurang'),
              _legenda(const Color(0xFF16A34A), 'Gizi baik (-2 sampai +1 SD)'),
              _legenda(const Color(0xFFEA580C), 'Gizi lebih'),
              _legenda(const Color(0xFFDC2626), 'Obesitas'),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Palet.mint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              'Pengukuran terakhir: IMT ${fmt1(terakhir.bmi)} pada usia ${GiziAnak.labelUsia(terakhir.bulan)}, z-score ${fmtZ(z)} ($kategori). ${titik.length > 1 ? 'Perhatikan arah garis: pertumbuhan yang sehat biasanya mengikuti kurva yang sama dari waktu ke waktu.' : 'Tambah pengukuran berkala agar arah pertumbuhan anak terlihat.'}',
              style: GoogleFonts.plusJakartaSans(fontSize: 12, height: 1.5, color: Palet.redup),
            ),
          ),
        ],
      ),
    );
  }
}

class _Titik {
  final int bulan;
  final double bmi;
  final DateTime? tanggal;
  const _Titik(this.bulan, this.bmi, this.tanggal);
}

class _LukisKurva extends CustomPainter {
  final String gender;
  final List<_Titik> titik;
  final Color warnaGaris;

  _LukisKurva({
    required this.gender,
    required this.titik,
    required this.warnaGaris,
  });

  static const List<int> _zList = [-3, -2, -1, 0, 1, 2, 3];

  void _teks(
    Canvas canvas,
    String t,
    Offset pos, {
    double ukuran = 10,
    Color? warna,
    FontWeight berat = FontWeight.w500,
    bool tengah = false,
    bool kanan = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: t,
        style: GoogleFonts.plusJakartaSans(
          fontSize: ukuran,
          color: warna ?? Palet.redup,
          fontWeight: berat,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    var dx = pos.dx;
    if (tengah) dx -= tp.width / 2;
    if (kanan) dx -= tp.width;
    tp.paint(canvas, Offset(dx, pos.dy - tp.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    const kiri = 30.0;
    const kananRuang = 30.0;
    const atas = 8.0;
    const bawah = 26.0;
    final lebar = size.width - kiri - kananRuang;
    final tinggi = size.height - atas - bawah;
    if (lebar <= 0 || tinggi <= 0) return;

    // Rentang umur: sekitar titik pengukuran, minimal 3 tahun, dalam batas tabel WHO
    var lo = titik.first.bulan - 12;
    var hi = titik.last.bulan + 12;
    if (hi - lo < 36) {
      final tengah = (lo + hi) ~/ 2;
      lo = tengah - 18;
      hi = tengah + 18;
    }
    if (lo < umurAwalTabelBulan) {
      hi += umurAwalTabelBulan - lo;
      lo = umurAwalTabelBulan;
    }
    if (hi > umurAkhirTabelBulan) {
      lo -= hi - umurAkhirTabelBulan;
      hi = umurAkhirTabelBulan;
    }
    if (lo < umurAwalTabelBulan) lo = umurAwalTabelBulan;
    final rentang = (hi - lo).toDouble();

    // Nilai IMT tiap garis SD untuk tiap bulan
    final kurva = <int, List<double>>{};
    for (final z in _zList) {
      kurva[z] = [
        for (var b = lo; b <= hi; b++) GiziAnak.bmiPadaZ(gender, b, z.toDouble()),
      ];
    }

    var yMin = kurva[-3]!.reduce((a, b) => a < b ? a : b);
    var yMax = kurva[3]!.reduce((a, b) => a > b ? a : b);
    for (final t in titik) {
      if (t.bulan < lo || t.bulan > hi) continue;
      if (t.bmi < yMin) yMin = t.bmi;
      if (t.bmi > yMax) yMax = t.bmi;
    }
    yMin = (yMin - 0.5).floorToDouble();
    yMax = (yMax + 0.5).ceilToDouble();
    final rentangY = yMax - yMin;

    double px(num bulan) => kiri + (bulan - lo) / rentang * lebar;
    double py(double v) => atas + (yMax - v) / rentangY * tinggi;

    // Garis bantu mendatar dan angka sumbu IMT
    final langkahY = rentangY > 14 ? 4.0 : (rentangY > 7 ? 2.0 : 1.0);
    final garis = Paint()
      ..color = Palet.tepi
      ..strokeWidth = 1;
    for (var v = (yMin / langkahY).ceil() * langkahY; v <= yMax; v += langkahY) {
      final y = py(v);
      canvas.drawLine(Offset(kiri, y), Offset(kiri + lebar, y), garis);
      _teks(canvas, v.toStringAsFixed(0), Offset(kiri - 6, y), kanan: true);
    }

    // Angka sumbu umur (tahun)
    final langkahX = rentang > 96 ? 24 : 12;
    var mulai = ((lo + langkahX - 1) ~/ langkahX) * langkahX;
    for (var b = mulai; b <= hi; b += langkahX) {
      final x = px(b);
      canvas.drawLine(Offset(x, atas), Offset(x, atas + tinggi), garis);
      _teks(
        canvas,
        '${b ~/ 12} th',
        Offset(x, atas + tinggi + 14),
        tengah: true,
      );
    }

    canvas.save();
    canvas.clipRect(Rect.fromLTWH(kiri, atas, lebar, tinggi));

    // Pita warna antar garis SD
    Path pita(int zAtas, int zBawah) {
      final p = Path();
      final a = kurva[zAtas]!;
      final c = kurva[zBawah]!;
      for (var i = 0; i < a.length; i++) {
        final x = px(lo + i);
        if (i == 0) {
          p.moveTo(x, py(a[i]));
        } else {
          p.lineTo(x, py(a[i]));
        }
      }
      for (var i = c.length - 1; i >= 0; i--) {
        p.lineTo(px(lo + i), py(c[i]));
      }
      p.close();
      return p;
    }

    final alpha = Palet.gelap ? 70 : 48;
    void isi(int zAtas, int zBawah, Color warna) {
      canvas.drawPath(
        pita(zAtas, zBawah),
        Paint()..color = warna.withAlpha(alpha),
      );
    }

    isi(-2, -3, const Color(0xFFF59E0B)); // gizi kurang
    isi(1, -2, const Color(0xFF16A34A)); // gizi baik
    isi(2, 1, const Color(0xFFEA580C)); // gizi lebih
    isi(3, 2, const Color(0xFFDC2626)); // obesitas

    // Garis SD
    for (final z in _zList) {
      final data = kurva[z]!;
      final jalur = Path();
      for (var i = 0; i < data.length; i++) {
        final x = px(lo + i);
        if (i == 0) {
          jalur.moveTo(x, py(data[i]));
        } else {
          jalur.lineTo(x, py(data[i]));
        }
      }
      final utama = z == 0;
      final tepiLuar = z.abs() == 3;
      canvas.drawPath(
        jalur,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = utama ? 2 : 1
          ..color = utama
              ? const Color(0xFF16A34A)
              : (tepiLuar
                  ? (z < 0 ? const Color(0xFFF59E0B) : const Color(0xFFDC2626))
                  : Palet.redup.withAlpha(120)),
      );
    }

    // Garis dan titik pengukuran anak
    final posisi = <Offset>[
      for (final t in titik) Offset(px(t.bulan), py(t.bmi)),
    ];
    if (posisi.length > 1) {
      final jalur = Path()..moveTo(posisi.first.dx, posisi.first.dy);
      for (final o in posisi.skip(1)) {
        jalur.lineTo(o.dx, o.dy);
      }
      canvas.drawPath(
        jalur,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeJoin = StrokeJoin.round
          ..color = warnaGaris,
      );
    }
    for (var i = 0; i < posisi.length; i++) {
      final akhir = i == posisi.length - 1;
      canvas.drawCircle(
        posisi[i],
        akhir ? 7 : 5,
        Paint()..color = Palet.permukaan,
      );
      canvas.drawCircle(
        posisi[i],
        akhir ? 5 : 3.5,
        Paint()..color = warnaGaris,
      );
    }
    canvas.restore();

    // Label SD di sisi kanan
    for (final z in _zList) {
      final data = kurva[z]!;
      final y = py(data.last);
      final label = z > 0 ? '+$z' : '$z';
      _teks(
        canvas,
        label,
        Offset(kiri + lebar + 5, y),
        ukuran: 10,
        berat: z == 0 ? FontWeight.w800 : FontWeight.w600,
        warna: z == 0 ? const Color(0xFF16A34A) : null,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LukisKurva old) {
    return old.gender != gender ||
        old.titik.length != titik.length ||
        old.warnaGaris != warnaGaris ||
        old.titik.isNotEmpty &&
            titik.isNotEmpty &&
            (old.titik.last.bmi != titik.last.bmi ||
                old.titik.last.bulan != titik.last.bulan);
  }
}

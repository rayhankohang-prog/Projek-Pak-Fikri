import 'dart:math' as math;
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'animasi_grafik.dart';

// Cincin progres: busur berwarna mengisi lingkaran sesuai persentase,
// isi di tengahnya bebas (biasanya angka sisa kalori).
// Animasi disamakan dengan donut Latihan 7.2:
// - busur terisi dari jam 12 sampai targetnya (1200 ms, easeOutCubic),
// - lencana persen di ujung busur ikut naik (count-up) + fade-in/membesar,
// - ketuk cincin: busur menebal 19% dan lencana tetap tampil,
// - diputar ulang saat menu dibuka lagi atau progres berubah.
class CincinKalori extends StatefulWidget {
  final double progres; // 0 sampai 1 (lebih dari 1 dianggap penuh)
  final Color warna;
  final double ukuran;
  final double tebal;
  final Widget child;

  const CincinKalori({
    super.key,
    required this.progres,
    required this.warna,
    required this.child,
    this.ukuran = 150,
    this.tebal = 14,
  });

  @override
  State<CincinKalori> createState() => _CincinKaloriState();
}

class _CincinKaloriState extends State<CincinKalori>
    with TickerProviderStateMixin {
  late final MasukGrafik _masuk;
  late final PilihGrafik _pilih;
  bool _sudahMulai = false;

  // Bagian busur yang digambar (0..1).
  double get _akhir => widget.progres.isFinite
      ? widget.progres.clamp(0.0, 1.0).toDouble()
      : 0.0;

  // Persen apa adanya (boleh lebih dari 100% untuk lencana).
  double get _persen => widget.progres.isFinite ? widget.progres : 0.0;

  @override
  void initState() {
    super.initState();
    _masuk = MasukGrafik(this);
    _pilih = PilihGrafik(this);
    PemicuGrafik.nilai.addListener(_putarUlang);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_sudahMulai) {
      _sudahMulai = true;
      _masuk.putar(context);
    }
  }

  @override
  void didUpdateWidget(covariant CincinKalori lama) {
    super.didUpdateWidget(lama);
    // Progres berubah -> isi lagi dari 0%. Sama persis -> tidak diulang.
    if (lama.progres != widget.progres) _putarUlang();
  }

  @override
  void dispose() {
    PemicuGrafik.nilai.removeListener(_putarUlang);
    _masuk.dispose();
    _pilih.dispose();
    super.dispose();
  }

  void _putarUlang() {
    if (!mounted) return;
    _pilih.reset();
    _masuk.putar(context);
  }

  void _ketuk() {
    if (!_masuk.selesai) return; // abaikan saat masih mengisi
    _pilih.pilih(0);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.ukuran,
      height: widget.ukuran,
      child: Semantics(
        label: 'Cincin progres kalori ${(_persen * 100).round()} persen',
        child: RepaintBoundary(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (_) => _ketuk(),
            child: CustomPaint(
              painter: _LukisCincin(
                akhir: _akhir,
                persen: _persen,
                warna: widget.warna,
                jalur: Palet.tepi,
                tebal: widget.tebal,
                masuk: _masuk.animasi,
                pilihAnim: _pilih.kontrol,
                pilihan: _pilih.pilihan,
              ),
              child: Center(child: widget.child),
            ),
          ),
        ),
      ),
    );
  }
}

class _LukisCincin extends CustomPainter {
  final double akhir; // porsi busur yang digambar (0..1)
  final double persen; // angka pada lencana (boleh > 1)
  final Color warna;
  final Color jalur;
  final double tebal;
  final Animation<double> masuk;
  final Animation<double> pilihAnim;
  final ValueListenable<PilihanGrafik> pilihan;

  // `repaint:` membuat paint() dipanggil tiap tick animasi tanpa membangun
  // ulang widget.
  _LukisCincin({
    required this.akhir,
    required this.persen,
    required this.warna,
    required this.jalur,
    required this.tebal,
    required this.masuk,
    required this.pilihAnim,
    required this.pilihan,
  }) : super(repaint: Listenable.merge([masuk, pilihAnim, pilihan]));

  @override
  void paint(Canvas canvas, Size size) {
    final sisi = size.shortestSide;
    // Sisakan ruang di tepi agar lencana persen tidak terpotong.
    final radius = (sisi - tebal) / 2 - sisi * 0.047;
    if (radius <= 0) return;
    final pusat = size.center(Offset.zero);
    final kotak = Rect.fromCircle(center: pusat, radius: radius);

    final p = masuk.value.clamp(0.0, 1.0).toDouble();
    final t = pilihAnim.value;
    final pil = pilihan.value;
    final fokus =
        AnimasiGrafik.lerp(pil.lama >= 0 ? 1 : 0, pil.baru >= 0 ? 1 : 0, t);

    // Cincin latar
    final cat = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = tebal
      ..strokeCap = StrokeCap.butt
      ..isAntiAlias = true
      ..color = jalur;
    canvas.drawCircle(pusat, radius, cat);

    if (akhir <= 0) return;
    final sapu = math.pi * 2 * akhir * p;
    if (sapu < 0.002) return;

    // Busur terpilih menebal 19% (sama dengan donut).
    cat
      ..strokeWidth = tebal * (1 + AnimasiGrafik.tebalPilih * fokus)
      ..strokeCap = StrokeCap.round
      ..color = warna;
    canvas.drawArc(kotak, -math.pi / 2, sapu, false, cat);

    // Lencana persen di ujung busur: fade-in + membesar, angka count-up.
    final k = AnimasiGrafik.kLencana(p);
    if (k <= 0) return;
    final sudut = -math.pi / 2 + sapu;
    final posisi = pusat + Offset(math.cos(sudut) * radius, math.sin(sudut) * radius);
    LukisBantu.lencana(
      canvas,
      Offset.zero & size,
      '${(persen * 100 * p).round()}%',
      posisi,
      k,
    );
  }

  @override
  bool shouldRepaint(covariant _LukisCincin lama) {
    return lama.akhir != akhir ||
        lama.persen != persen ||
        lama.warna != warna ||
        lama.jalur != jalur ||
        lama.tebal != tebal;
  }
}

import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// Cincin progres: busur berwarna mengisi lingkaran sesuai persentase,
// isi di tengahnya bebas (biasanya angka sisa kalori).
class CincinKalori extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final akhir = progres.isNaN ? 0.0 : progres.clamp(0.0, 1.0).toDouble();
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: akhir),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, nilai, _) {
        return SizedBox(
          width: ukuran,
          height: ukuran,
          child: CustomPaint(
            painter: _LukisCincin(
              progres: nilai,
              warna: warna,
              jalur: Palet.tepi,
              tebal: tebal,
            ),
            child: Center(child: child),
          ),
        );
      },
    );
  }
}

class _LukisCincin extends CustomPainter {
  final double progres;
  final Color warna;
  final Color jalur;
  final double tebal;

  _LukisCincin({
    required this.progres,
    required this.warna,
    required this.jalur,
    required this.tebal,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final kotak = (Offset.zero & size).deflate(tebal / 2);
    final cat = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = tebal
      ..strokeCap = StrokeCap.round;

    cat.color = jalur;
    canvas.drawArc(kotak, 0, math.pi * 2, false, cat);

    if (progres > 0) {
      cat.color = warna;
      canvas.drawArc(kotak, -math.pi / 2, math.pi * 2 * progres, false, cat);
    }
  }

  @override
  bool shouldRepaint(covariant _LukisCincin old) {
    return old.progres != progres || old.warna != warna || old.jalur != jalur;
  }
}

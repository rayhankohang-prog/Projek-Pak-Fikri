import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

// Satu bagian pada skala: batas bawah, batas atas, warna, dan namanya
class SegmenSkala {
  final double dari;
  final double sampai;
  final Color warna;
  final String label;
  const SegmenSkala(this.dari, this.sampai, this.warna, this.label);
}

// Skala berwarna dengan penanda posisi nilai. Dipakai untuk BMI dewasa
// dan z-score IMT/U anak, supaya hasil terlihat letaknya, bukan hanya angkanya.
class SkalaGauge extends StatelessWidget {
  final String judul;
  final String nilaiTeks;
  final double nilai;
  final List<SegmenSkala> segmen;
  final Color warnaNilai;
  final List<String> penanda;

  const SkalaGauge({
    super.key,
    required this.judul,
    required this.nilaiTeks,
    required this.nilai,
    required this.segmen,
    required this.warnaNilai,
    this.penanda = const [],
  });

  double get _min => segmen.first.dari;
  double get _max => segmen.last.sampai;

  @override
  Widget build(BuildContext context) {
    final posisi = ((nilai - _min) / (_max - _min)).clamp(0.0, 1.0).toDouble();
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  judul,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                nilaiTeks,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: warnaNilai,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, box) {
              final lebar = box.maxWidth;
              const tinggiBar = 10.0;
              const ukuranPenanda = 18.0;
              final kiri = (lebar * posisi - ukuranPenanda / 2)
                  .clamp(0.0, lebar - ukuranPenanda)
                  .toDouble();
              return SizedBox(
                height: ukuranPenanda,
                child: Stack(
                  alignment: Alignment.centerLeft,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(tinggiBar),
                      child: SizedBox(
                        height: tinggiBar,
                        width: lebar,
                        child: Row(
                          children: [
                            for (final s in segmen)
                              Expanded(
                                flex: ((s.sampai - s.dari) * 1000).round(),
                                child: Container(color: s.warna),
                              ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: kiri,
                      child: Container(
                        width: ukuranPenanda,
                        height: ukuranPenanda,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: warnaNilai, width: 3.5),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(50),
                              blurRadius: 4,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final s in segmen)
                Expanded(
                  flex: ((s.sampai - s.dari) * 1000).round(),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      s.label,
                      maxLines: 1,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Colors.black54,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (penanda.isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final t in penanda)
                  Text(
                    t,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10,
                      color: Colors.black38,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

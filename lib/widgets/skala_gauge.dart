import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import 'animasi_grafik.dart';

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
// Animasi disamakan dengan grafik Latihan 7.2: bar terisi dari kiri dan
// penanda meluncur ke posisinya (1200 ms, easeOutCubic), label muncul
// setelah 25% progres, dan diputar ulang saat menu dibuka lagi.
class SkalaGauge extends StatefulWidget {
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

  @override
  State<SkalaGauge> createState() => _SkalaGaugeState();
}

class _SkalaGaugeState extends State<SkalaGauge>
    with SingleTickerProviderStateMixin {
  late final MasukGrafik _masuk;
  bool _sudahMulai = false;

  double get _min => widget.segmen.first.dari;
  double get _max => widget.segmen.last.sampai;

  @override
  void initState() {
    super.initState();
    _masuk = MasukGrafik(this);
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
  void didUpdateWidget(covariant SkalaGauge lama) {
    super.didUpdateWidget(lama);
    // Nilai berubah -> penanda meluncur lagi dari awal.
    if (lama.nilai != widget.nilai) _putarUlang();
  }

  @override
  void dispose() {
    PemicuGrafik.nilai.removeListener(_putarUlang);
    _masuk.dispose();
    super.dispose();
  }

  void _putarUlang() {
    if (!mounted) return;
    _masuk.putar(context);
  }

  @override
  Widget build(BuildContext context) {
    final posisi =
        ((widget.nilai - _min) / (_max - _min)).clamp(0.0, 1.0).toDouble();

    return Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        decoration: BoxDecoration(
          color: Palet.permukaan,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Palet.tepi),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(10),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        // Animasi hanya membangun ulang isi gauge ini (kecil), bukan halaman.
        child: AnimatedBuilder(
          animation: _masuk.animasi,
          builder: (context, _) {
            final p = _masuk.animasi.value.clamp(0.0, 1.0).toDouble();
            final k = AnimasiGrafik.kLencana(p); // label muncul setelah 25%
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.judul,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Opacity(
                      opacity: k,
                      child: Text(
                        widget.nilaiTeks,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: widget.warnaNilai,
                        ),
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
                    // Penanda meluncur dari kiri sampai posisi nilainya.
                    final kiri = (lebar * posisi * p - ukuranPenanda / 2)
                        .clamp(0.0, lebar - ukuranPenanda)
                        .toDouble();
                    final munculPenanda = (p / 0.2).clamp(0.0, 1.0).toDouble();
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
                              child: Stack(
                                children: [
                                  // Jalur kosong di belakang warna
                                  Positioned.fill(
                                    child: ColoredBox(color: Palet.segmen),
                                  ),
                                  // Warna skala terisi dari kiri sesuai progres
                                  Positioned.fill(
                                    child: ClipRect(
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        widthFactor: p,
                                        child: SizedBox(
                                          height: tinggiBar,
                                          width: lebar,
                                          child: Row(
                                            children: [
                                              for (final s in widget.segmen)
                                                Expanded(
                                                  flex: ((s.sampai - s.dari) * 1000)
                                                      .round(),
                                                  child: Container(color: s.warna),
                                                ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            left: kiri,
                            child: Opacity(
                              opacity: munculPenanda,
                              child: Container(
                                width: ukuranPenanda,
                                height: ukuranPenanda,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: widget.warnaNilai,
                                    width: 3.5,
                                  ),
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
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                Opacity(
                  opacity: k,
                  child: Row(
                    children: [
                      for (final s in widget.segmen)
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
                                color: Palet.redup,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (widget.penanda.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Opacity(
                    opacity: k,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (final t in widget.penanda)
                          Text(
                            t,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10,
                              color: Palet.samar,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            );
          },
        ),
    );
  }
}

import 'package:flutter/material.dart';

// =====================================================================
// transisi_muncul.dart
// FUNGSI : Perpindahan mulus dari skeleton ke isi asli (sama dengan
//          Latihan 7.2):
//          - skeleton memudar (fade out) saja,
//          - isi asli muncul dengan fade-in + naik sedikit (slide) +
//            membesar halus dari 96% ke 100% (scale).
//          Tidak ada loncatan ukuran: kedua tampilan ditumpuk dalam satu
//          ruang, dan isi tidak dibangun ulang saat setState biasa
//          (kuncinya tetap), jadi animasi hanya jalan sekali.
//          Jika "kurangi animasi" aktif, pergantian terjadi seketika.
// DIPAKAI: data_page.dart
// =====================================================================
class TransisiMuncul extends StatelessWidget {
  final bool tampilSkeleton; // true = skeleton, false = isi asli
  final Widget skeleton;
  final Widget isi;
  final Duration durasi;
  final double geser; // jarak naik (pecahan tinggi), 0 = tanpa slide
  final double skalaAwal; // 1 = tanpa scale
  final bool penuh; // true = mengisi ruang induk (halaman penuh)

  const TransisiMuncul({
    super.key,
    required this.tampilSkeleton,
    required this.skeleton,
    required this.isi,
    this.durasi = const Duration(milliseconds: 450),
    this.geser = 0.03,
    this.skalaAwal = 0.96,
    this.penuh = true,
  });

  static const _kunciSkeleton = ValueKey('skeleton');
  static const _kunciIsi = ValueKey('isi');

  @override
  Widget build(BuildContext context) {
    final kurangiGerak = MediaQuery.disableAnimationsOf(context);

    return AnimatedSwitcher(
      duration: kurangiGerak ? Duration.zero : durasi,
      reverseDuration: kurangiGerak ? Duration.zero : durasi * 0.6,
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      // Tumpuk anak lama + baru dalam satu ruang -> tidak ada layout loncat.
      layoutBuilder: (sekarang, sebelumnya) {
        return Stack(
          fit: penuh ? StackFit.expand : StackFit.loose,
          alignment: Alignment.center,
          children: [...sebelumnya, if (sekarang != null) sekarang],
        );
      },
      transitionBuilder: (anak, animasi) {
        // Skeleton cukup memudar; efek geser/scale hanya untuk isi asli.
        if (anak.key == _kunciSkeleton) {
          return FadeTransition(opacity: animasi, child: anak);
        }
        return FadeTransition(
          opacity: animasi,
          child: SlideTransition(
            position: Tween<Offset>(begin: Offset(0, geser), end: Offset.zero)
                .animate(animasi),
            child: ScaleTransition(
              scale: Tween<double>(begin: skalaAwal, end: 1).animate(animasi),
              child: anak,
            ),
          ),
        );
      },
      child: tampilSkeleton
          ? KeyedSubtree(key: _kunciSkeleton, child: skeleton)
          : KeyedSubtree(key: _kunciIsi, child: isi),
    );
  }
}

import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';
import '../utils/helper.dart';
import 'animasi_grafik.dart';

// =====================================================================
// angka_naik.dart
// FUNGSI : Angka yang NAIK dari 0 ke target dengan halus (count-up),
//          sama dengan Latihan 7.2:
//          - Kurva easeOutCubic.
//          - Digit bergaya tabular (lebar sama) dan ukuran teks dikunci ke
//            angka akhir -> tidak ada angka yang goyang/melompat.
//          - Saat nilai berubah, angka meluncur dari nilai yang sedang
//            tampil ke nilai baru (tidak balik ke 0).
//          - ikutPemicu: true -> ikut diputar ulang bersama grafik
//            (lihat PemicuGrafik di animasi_grafik.dart).
//          - Menghormati pengaturan "kurangi animasi" milik sistem.
// DIPAKAI: asupan_page.dart (angka di tengah cincin kalori)
// =====================================================================
class AngkaNaik extends StatelessWidget {
  final int nilai;
  final String awalan; // mis. 'Rp '
  final String akhiran; // mis. ' kkal'
  final TextStyle gaya;
  final Duration durasi;
  final bool ikutPemicu;

  const AngkaNaik({
    super.key,
    required this.nilai,
    required this.gaya,
    this.awalan = '',
    this.akhiran = '',
    this.durasi = const Duration(milliseconds: 600),
    this.ikutPemicu = false,
  });

  Widget _angka(BuildContext context, Key? kunci) {
    // Digit selebar sama: angka yang berganti tidak membuat teks melebar-
    // menyempit tiap frame (penyebab tampilan "patah-patah").
    final gayaTetap = gaya.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final akhir = '$awalan${fmtInt(nilai)}$akhiran';
    final kurangiGerak = MediaQuery.disableAnimationsOf(context);

    return Semantics(
      label: akhir,
      child: ExcludeSemantics(
        child: TweenAnimationBuilder<double>(
          key: kunci,
          // begin hanya dipakai saat pertama muncul; setelah itu animasi
          // berjalan dari nilai yang sedang tampil ke nilai baru.
          tween: Tween<double>(begin: 0, end: nilai.toDouble()),
          duration: kurangiGerak ? Duration.zero : durasi,
          curve: Curves.easeOutCubic,
          builder: (context, v, _) {
            return Stack(
              children: [
                // Teks akhir (tak terlihat) mengunci lebar & tinggi.
                Opacity(opacity: 0, child: Text(akhir, style: gayaTetap)),
                Text('$awalan${fmtInt(v.round())}$akhiran', style: gayaTetap),
              ],
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!ikutPemicu) return _angka(context, null);

    // Kunci berubah (pemicu / nilai) -> animasi mulai lagi dari 0,
    // sama seperti cincin yang diputar ulang.
    return ValueListenableBuilder<int>(
      valueListenable: PemicuGrafik.nilai,
      builder: (context, pemicu, _) =>
          _angka(context, ValueKey<String>('$pemicu-$nilai')),
    );
  }
}

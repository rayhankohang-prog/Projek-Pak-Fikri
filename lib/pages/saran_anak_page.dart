import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../state/app_state.dart';
import '../widgets/asisten_kartu.dart';
import '../widgets/bento_card.dart';
import '../widgets/parallax_header.dart';
import '../widgets/saran_anak_card.dart';

// Menu "Saran" untuk profil anak (pengganti menu Program milik dewasa)
class SaranAnakPage extends StatelessWidget {
  final VoidCallback onKeHitung;
  const SaranAnakPage({super.key, required this.onKeHitung});

  Widget _kosong() {
    return BentoCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Icon(Icons.child_care, size: 44, color: Colors.black38),
          const SizedBox(height: 12),
          Text(
            'Nilai status gizi dulu',
            style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            'Saran disusun dari hasil penilaian IMT anak, jadi isi berat dan tinggi di menu Hitung lebih dulu.',
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              height: 1.5,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: onKeHitung, child: const Text('Ke menu Hitung')),
        ],
      ),
    );
  }

  Widget _kapanKeDokter() {
    const daftar = [
      'Berat badan anak turun, atau tidak naik dalam beberapa pengukuran berturut-turut.',
      'Nafsu makan menurun dalam waktu lama atau anak sering sakit.',
      'Anak tampak lemas, mudah lelah, atau pertumbuhannya terasa tertinggal dari teman sebayanya.',
      'Orang tua merasa khawatir. Tidak perlu menunggu hasil aplikasi berubah.',
    ];
    return BentoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Kapan perlu ke tenaga kesehatan',
            style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          for (final d in daftar)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 3, right: 8),
                    child: Icon(Icons.circle, size: 6, color: Colors.black45),
                  ),
                  Expanded(
                    child: Text(
                      d,
                      style: GoogleFonts.plusJakartaSans(fontSize: 13, height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppState.instance,
      builder: (context, _) {
        final s = AppState.instance;
        final c = s.terbaru;
        final ada = c != null && c.anak;
        return CustomScrollView(
          primary: false,
          slivers: [
            const ParallaxHeader(
              title: 'Saran',
              subtitle: 'Panduan umum sesuai status gizi anak',
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 130),
              sliver: SliverToBoxAdapter(
                child: ada
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SaranAnakCard(kategori: c!.kategori),
                          const SizedBox(height: 12),
                          _kapanKeDokter(),
                          const SizedBox(height: 12),
                          const AsistenKartu(),
                        ],
                      )
                    : _kosong(),
              ),
            ),
          ],
        );
      },
    );
  }
}

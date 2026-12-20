import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/saran_anak.dart';
import '../theme/app_theme.dart';
import 'bento_card.dart';

// Kartu saran untuk orang tua, warnanya mengikuti tingkat perhatian
class SaranAnakCard extends StatelessWidget {
  final String kategori;
  const SaranAnakCard({super.key, required this.kategori});

  @override
  Widget build(BuildContext context) {
    final s = SaranAnak.untuk(kategori);
    late final Color latar;
    late final Color tepi;
    late final Color teks;
    late final IconData ikon;
    if (s.tingkat == 0) {
      latar = Palet.gelap ? const Color(0xFF12301F) : const Color(0xFFEAF7EE);
      tepi = const Color(0xFF16A34A);
      teks = Palet.gelap ? const Color(0xFFA7E8BF) : const Color(0xFF166534);
      ikon = Icons.check_circle_outline;
    } else if (s.tingkat == 1) {
      latar = Palet.peringatanLatar;
      tepi = const Color(0xFFF59E0B);
      teks = Palet.peringatanTeks;
      ikon = Icons.info_outline;
    } else {
      latar = Palet.gelap ? const Color(0xFF3A1717) : const Color(0xFFFDECEC);
      tepi = const Color(0xFFDC2626);
      teks = Palet.gelap ? const Color(0xFFF7B4B4) : const Color(0xFF7F1D1D);
      ikon = Icons.local_hospital_outlined;
    }

    return BentoCard(
      color: latar,
      borderColor: tepi,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(ikon, color: tepi),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  s.judul,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: teks,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            s.ringkas,
            style: GoogleFonts.plusJakartaSans(fontSize: 13, height: 1.5, color: teks),
          ),
          const SizedBox(height: 10),
          for (final p in s.poin)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 7, right: 8),
                    child: Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(color: tepi, shape: BoxShape.circle),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      p,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        height: 1.5,
                        color: teks,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 4),
          Text(
            SaranAnak.catatanKaki,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              height: 1.4,
              fontStyle: FontStyle.italic,
              color: teks.withAlpha(190),
            ),
          ),
        ],
      ),
    );
  }
}

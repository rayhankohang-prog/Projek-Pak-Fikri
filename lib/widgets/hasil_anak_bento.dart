import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/catatan.dart';
import '../utils/gizi_anak.dart';
import '../utils/helper.dart';
import 'bento_card.dart';
import 'kategori_chip.dart';
import 'skala_gauge.dart';
import '../theme/app_theme.dart';

// Hasil penilaian anak (IMT menurut umur) dalam susunan bento
class HasilAnakBento extends StatelessWidget {
  final Catatan c;
  const HasilAnakBento({super.key, required this.c});

  @override
  Widget build(BuildContext context) {
    final warna = warnaKategori(c.kategori);
    final bulan = c.usiaBulan ?? 0;
    final z = c.zscore ?? 0;
    final rentang = GiziAnak.rentangImtNormal(c.gender, bulan);
    final m = c.tinggi / 100;
    final beratMin = rentang[0] * m * m;
    final beratMax = rentang[1] * m * m;

    return Column(
      children: [
        SizedBox(
          height: 220,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 3,
                child: BentoCard(
                  color: warna.withAlpha(22),
                  borderColor: warna.withAlpha(70),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'IMT',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Palet.redup,
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              fmt1(c.bmi),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 52,
                                fontWeight: FontWeight.w800,
                                color: warna,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          KategoriChip(c.kategori),
                        ],
                      ),
                      Text(
                        'Dinilai menurut usia dan jenis kelamin anak.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          height: 1.4,
                          color: Palet.redup,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    Expanded(
                      child: BentoStat(
                        icon: Icons.cake_outlined,
                        label: 'Usia',
                        value: GiziAnak.labelUsia(bulan),
                        sub: 'saat dicatat',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: BentoStat(
                        icon: Icons.query_stats,
                        label: 'Z-score IMT/U',
                        value: fmtZ(z),
                        sub: 'normal: -2 s.d. +1',
                        color: warna,
                        textColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 108,
          child: Row(
            children: [
              Expanded(
                child: BentoStat(
                  icon: Icons.straighten,
                  label: 'IMT normal usia ini',
                  value: '${fmt1(rentang[0])} - ${fmt1(rentang[1])}',
                  sub: '-2 SD sampai +1 SD',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: BentoStat(
                  icon: Icons.monitor_weight_outlined,
                  label: 'Berat normal',
                  value: '${fmt1(beratMin)} - ${fmt1(beratMax)} kg',
                  sub: 'untuk tinggi ini',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SkalaGauge(
          judul: 'Posisi z-score IMT/U',
          nilaiTeks: '${fmtZ(z)} · ${c.kategori}',
          nilai: z,
          warnaNilai: warna,
          segmen: [
            SegmenSkala(-4, -3, warnaKategori('Gizi buruk'), 'Buruk'),
            SegmenSkala(-3, -2, warnaKategori('Gizi kurang'), 'Kurang'),
            SegmenSkala(-2, 1, warnaKategori('Gizi baik'), 'Gizi baik'),
            SegmenSkala(1, 2, warnaKategori('Gizi lebih'), 'Lebih'),
            SegmenSkala(2, 4, warnaKategori('Obesitas'), 'Obesitas'),
          ],
        ),
      ],
    );
  }
}

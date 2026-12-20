import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/catatan.dart';
import '../utils/helper.dart';
import 'bento_card.dart';
import 'kategori_chip.dart';
import 'skala_gauge.dart';
import '../theme/app_theme.dart';

// Hasil perhitungan dalam susunan bento
class HasilBento extends StatelessWidget {
  final Catatan c;
  const HasilBento({super.key, required this.c});

  String _arti(String k) {
    switch (k) {
      case 'Kurus':
        return 'Di bawah rentang normal untuk tinggimu.';
      case 'Normal':
        return 'Berat badanmu berada di rentang normal.';
      case 'Gemuk':
        return 'Di atas rentang normal untuk tinggimu.';
      default:
        return 'Jauh di atas rentang normal untuk tinggimu.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final warna = warnaKategori(c.kategori);
    final rentang = Kalkulator.rentangBeratSehat(c.tinggi);
    final minimum = rentang[0];
    final maksimum = rentang[1];

    String selisihTeks;
    String selisihSub;
    if (c.berat < minimum) {
      selisihTeks = '+${fmt1(minimum - c.berat)} kg';
      selisihSub = 'menuju rentang sehat';
    } else if (c.berat > maksimum) {
      selisihTeks = '-${fmt1(c.berat - maksimum)} kg';
      selisihSub = 'menuju rentang sehat';
    } else {
      selisihTeks = 'Sudah pas';
      selisihSub = 'dalam rentang sehat';
    }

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
                        'BMI',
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
                        _arti(c.kategori),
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
                        icon: Icons.bolt_outlined,
                        label: 'BMR',
                        value: '${fmtInt(c.bmr)} kkal',
                        sub: 'energi dasar',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: BentoStat(
                        icon: Icons.local_fire_department_outlined,
                        label: 'Kalori harian',
                        value: '${fmtInt(c.kalori)} kkal',
                        sub: 'aktivitas ${c.aktivitas.toLowerCase()}',
                        color: Theme.of(context).colorScheme.primary,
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
                  icon: Icons.monitor_weight_outlined,
                  label: 'Rentang berat sehat',
                  value: '${fmt1(minimum)} - ${fmt1(maksimum)} kg',
                  sub: 'BMI 18,5 - 24,9',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: BentoStat(
                  icon: Icons.straighten,
                  label: 'Selisih berat',
                  value: selisihTeks,
                  sub: selisihSub,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SkalaGauge(
          judul: 'Posisi BMI kamu',
          nilaiTeks: '${fmt1(c.bmi)} · ${c.kategori}',
          nilai: c.bmi,
          warnaNilai: warna,
          segmen: [
            SegmenSkala(15, 18.5, warnaKategori('Kurus'), 'Kurus'),
            SegmenSkala(18.5, 25, warnaKategori('Normal'), 'Normal'),
            SegmenSkala(25, 30, warnaKategori('Gemuk'), 'Gemuk'),
            SegmenSkala(30, 40, warnaKategori('Obesitas'), 'Obesitas'),
          ],
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/helper.dart';

class KategoriChip extends StatelessWidget {
  final String kategori;
  const KategoriChip(this.kategori, {super.key});

  @override
  Widget build(BuildContext context) {
    final warna = warnaKategori(kategori);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: warna.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        kategori,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: warna,
        ),
      ),
    );
  }
}

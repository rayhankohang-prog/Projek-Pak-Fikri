import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

// Kartu dasar bergaya bento: sudut membulat, tepi tipis, bayangan halus
class BentoCard extends StatelessWidget {
  final Widget child;
  final Color? color;
  final Color? borderColor;
  final EdgeInsetsGeometry padding;

  const BentoCard({
    super.key,
    required this.child,
    this.color,
    this.borderColor,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? Palet.permukaan,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor ?? Palet.tepi),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

// Kartu angka kecil: label di atas, nilai besar, keterangan opsional di bawah.
// Pakai di dalam ruang dengan tinggi yang sudah ditentukan (SizedBox/Expanded).
class BentoStat extends StatelessWidget {
  final IconData? icon;
  final String label;
  final String value;
  final String? sub;
  final Color? color;
  final Color? textColor;

  const BentoStat({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.sub,
    this.color,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final utama = textColor ?? Palet.teks;
    final redup = textColor == null ? Palet.redup : textColor!.withAlpha(200);
    return BentoCard(
      color: color,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: redup),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(fontSize: 12, color: redup),
                ),
              ),
            ],
          ),
          // Flexible: angka mengecil bila ruang sempit, bukan meluber
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: utama,
                ),
              ),
            ),
          ),
          if (sub != null)
            Text(
              sub!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(fontSize: 11, color: redup),
            ),
        ],
      ),
    );
  }
}

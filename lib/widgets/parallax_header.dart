import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

// Header dengan latar parallax: latar bergerak lebih lambat dari isi saat discroll
// dan header tetap menempel (pinned) di atas dalam bentuk app bar kecil
class ParallaxHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const ParallaxHeader({super.key, required this.title, required this.subtitle});

  Widget _lingkaran(double ukuran, int alpha) {
    return Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withAlpha(alpha),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SliverAppBar(
      pinned: true,
      // Header hijau: ikon status bar selalu putih
      systemOverlayStyle: SystemUiOverlayStyle.light,
      expandedHeight: 210,
      backgroundColor: cs.primary,
      foregroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      automaticallyImplyLeading: false,
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.parallax,
        centerTitle: false,
        titlePadding: const EdgeInsetsDirectional.only(start: 20, bottom: 14),
        title: Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        background: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [cs.primary, const Color(0xFF0B5D4F)],
                ),
              ),
            ),
            Positioned(right: -40, top: -30, child: _lingkaran(190, 30)),
            Positioned(left: -60, bottom: -70, child: _lingkaran(220, 22)),
            Positioned(right: 60, bottom: 30, child: _lingkaran(60, 26)),
            Positioned(
              left: 20,
              right: 20,
              bottom: 70,
              child: Text(
                subtitle,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: Colors.white.withAlpha(210),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

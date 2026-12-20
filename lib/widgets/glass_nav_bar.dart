import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class GlassNavItem {
  final IconData icon;
  final String label;
  const GlassNavItem(this.icon, this.label);
}

// Bar navigasi melayang bergaya liquid glass: latar hijau transparan
// dengan blur, dan tombol aktif berbentuk kapsul bercahaya.
class GlassNavBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  final List<GlassNavItem> items;

  const GlassNavBar({
    super.key,
    required this.index,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(60),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(32),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                height: 72,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF0B5D4F).withAlpha(215),
                      const Color(0xFF063D34).withAlpha(225),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: Colors.white.withAlpha(46)),
                ),
                child: Row(
                  children: List.generate(items.length, (i) {
                    return Expanded(
                      child: _NavButton(
                        item: items[i],
                        aktif: i == index,
                        onTap: () => onTap(i),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final GlassNavItem item;
  final bool aktif;
  final VoidCallback onTap;

  const _NavButton({
    required this.item,
    required this.aktif,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: aktif,
      label: 'Menu ${item.label}',
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: aktif ? Colors.white.withAlpha(42) : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: aktif ? Colors.white.withAlpha(95) : Colors.transparent,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                item.icon,
                size: 22,
                color: Colors.white.withAlpha(aktif ? 255 : 170),
              ),
              const SizedBox(height: 2),
              Text(
                item.label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: aktif ? FontWeight.w700 : FontWeight.w500,
                  color: Colors.white.withAlpha(aktif ? 255 : 170),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

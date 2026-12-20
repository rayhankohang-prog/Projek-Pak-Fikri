import 'package:flutter/material.dart';

// Kartu yang naik sedikit dan bayangannya menebal saat di-hover (mouse)
// atau ditekan (layar sentuh)
class HoverCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const HoverCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  State<HoverCard> createState() => _HoverCardState();
}

class _HoverCardState extends State<HoverCard> {
  bool _aktif = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return MouseRegion(
      onEnter: (_) => setState(() => _aktif = true),
      onExit: (_) => setState(() => _aktif = false),
      child: Listener(
        onPointerDown: (_) => setState(() => _aktif = true),
        onPointerUp: (_) => setState(() => _aktif = false),
        onPointerCancel: (_) => setState(() => _aktif = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          transform: Matrix4.translationValues(0, _aktif ? -4 : 0, 0),
          padding: widget.padding,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: _aktif ? cs.primary : const Color(0xFFE3E8E7),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(_aktif ? 38 : 12),
                blurRadius: _aktif ? 18 : 8,
                offset: Offset(0, _aktif ? 10 : 3),
              ),
            ],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

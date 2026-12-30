import 'package:flutter/material.dart';
import '../pages/chat_page.dart';

// Tombol chat melayang. Bisa digeser, lalu menempel ke tepi kiri atau kanan.
// Posisi awal di kanan bawah, di atas bar navigasi.
class TombolChat extends StatefulWidget {
  const TombolChat({super.key});

  @override
  State<TombolChat> createState() => _TombolChatState();
}

class _TombolChatState extends State<TombolChat> {
  static const double _ukuran = 52;
  static const double _jarak = 12;
  // Diingat selama aplikasi berjalan
  static bool _kiri = false;
  static double _tinggi = 1; // 0 = paling atas, 1 = paling bawah
  Offset? _geser; // posisi sementara saat digeser

  void _buka() {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ChatPage()));
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final cs = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, batas) {
        const atas = 8.0;
        final xMaks = batas.maxWidth - _ukuran - _jarak;
        // padding.bottom sudah memuat tinggi bar navigasi (extendBody)
        final yMin = mq.padding.top + atas;
        var yMaks = batas.maxHeight - mq.padding.bottom - _ukuran - atas;
        if (yMaks < yMin) yMaks = yMin;
        final diam = Offset(_kiri ? _jarak : xMaks, yMin + (yMaks - yMin) * _tinggi);
        final pos = _geser ?? diam;
        return Stack(
          children: [
            AnimatedPositioned(
              duration: Duration(milliseconds: _geser == null ? 200 : 0),
              curve: Curves.easeOut,
              left: pos.dx,
              top: pos.dy,
              child: GestureDetector(
                onPanStart: (_) => setState(() => _geser = diam),
                onPanUpdate: (d) => setState(() {
                  final p = (_geser ?? diam) + d.delta;
                  _geser = Offset(
                    p.dx.clamp(_jarak, xMaks).toDouble(),
                    p.dy.clamp(yMin, yMaks).toDouble(),
                  );
                }),
                onPanEnd: (_) => setState(() {
                  final p = _geser ?? diam;
                  _kiri = p.dx + _ukuran / 2 < batas.maxWidth / 2;
                  _tinggi = yMaks == yMin ? 1 : (p.dy - yMin) / (yMaks - yMin);
                  _geser = null;
                }),
                child: Semantics(
                  button: true,
                  label: 'Buka Asisten Gizi',
                  child: Material(
                    color: cs.primary,
                    elevation: 6,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: _buka,
                      child: const SizedBox(
                        width: _ukuran,
                        height: _ukuran,
                        child: Icon(Icons.chat_bubble_outline, color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

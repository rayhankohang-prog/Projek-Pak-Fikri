import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../pages/chat_page.dart';
import 'bento_card.dart';
import '../theme/app_theme.dart';

// Kartu pintu masuk ke chat Asisten Gizi
class AsistenKartu extends StatelessWidget {
  const AsistenKartu({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ChatPage()),
        );
      },
      child: BentoCard(
        color: Palet.mint,
        borderColor: Palet.mintTepi,
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: cs.primary,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.chat_bubble_outline, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Asisten Gizi',
                    style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    'Tanya ide menu dan tips gizi. Ketuk untuk membuka chat.',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      height: 1.4,
                      color: Palet.redup,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: Palet.samar),
          ],
        ),
      ),
    );
  }
}

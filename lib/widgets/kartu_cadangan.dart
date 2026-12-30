import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../state/app_state.dart';
import 'bento_card.dart';

// Cadangkan dan pulihkan data lewat clipboard (tanpa package tambahan).
// Dipakai di menu Profil (profile_page.dart).
class KartuCadangan extends StatelessWidget {
  const KartuCadangan({super.key});

  void _pesan(ScaffoldMessengerState m, String teks) {
    m.showSnackBar(SnackBar(content: Text(teks)));
  }

  Future<void> _cadangkan(BuildContext context) async {
    final m = ScaffoldMessenger.of(context);
    final teks = await AppState.instance.eksporData();
    await Clipboard.setData(ClipboardData(text: teks));
    _pesan(m, 'Data disalin. Tempel dan simpan di Catatan, Drive, atau WhatsApp.');
  }

  Future<void> _pulihkan(BuildContext context) async {
    final m = ScaffoldMessenger.of(context);
    var teks = '';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Pulihkan data'),
        content: TextField(
          maxLines: 5,
          onChanged: (v) => teks = v,
          decoration: const InputDecoration(
            hintText: 'Tempel teks cadangan di sini',
            helperText: 'Semua data sekarang akan diganti.',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Pulihkan')),
        ],
      ),
    );
    if (ok != true) return;
    final berhasil = await AppState.instance.imporData(teks.trim());
    _pesan(m, berhasil ? 'Data berhasil dipulihkan' : 'Teks cadangan tidak valid');
  }

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Cadangan data', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _cadangkan(context),
            icon: const Icon(Icons.copy, size: 18),
            label: const Text('Salin cadangan'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => _pulihkan(context),
            icon: const Icon(Icons.restore, size: 18),
            label: const Text('Pulihkan dari teks'),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../models/asupan.dart';
import '../utils/helper.dart';
import 'input_dekor.dart';

// Form makanan isian sendiri. Dipakai di lembar "Tambah makanan" (asupan_page.dart).
// Mengembalikan null bila dibatalkan.
Future<Asupan?> isiMakananSendiri(
  BuildContext context, {
  required int profilId,
  required String tanggal,
  required String waktu,
}) {
  final kunci = GlobalKey<FormState>();
  var nama = '';
  final isi = <String, String>{};

  // Kolom angka. Kolom tidak wajib yang dikosongkan dihitung 0.
  Widget angka(String id, String label, String satuan,
      {bool wajib = false, double min = 0, double maks = 500}) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: TextFormField(
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: formatAngka,
        decoration: dekorInput(label, suffix: satuan),
        onChanged: (v) => isi[id] = v,
        validator: (v) {
          final teks = (v ?? '').trim();
          if (teks.isEmpty) return wajib ? 'Wajib diisi' : null;
          final n = keAngka(teks);
          return (n == null || n < min || n > maks) ? 'Tidak valid' : null;
        },
      ),
    );
  }

  double nilai(String id) => keAngka(isi[id] ?? '') ?? 0;

  return showDialog<Asupan>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Makanan sendiri'),
      scrollable: true,
      content: Form(
        key: kunci,
        child: Column(
          children: [
            TextFormField(
              maxLength: 40,
              decoration: dekorInput('Nama makanan'),
              onChanged: (v) => nama = v,
              validator: (v) => (v ?? '').trim().isEmpty ? 'Wajib diisi' : null,
            ),
            angka('gram', 'Berat', 'gram', wajib: true, min: 1, maks: 2000),
            angka('kkal', 'Kalori porsi ini', 'kkal', wajib: true, maks: 5000),
            angka('protein', 'Protein (opsional)', 'g'),
            angka('lemak', 'Lemak (opsional)', 'g'),
            angka('karbo', 'Karbohidrat (opsional)', 'g'),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
        FilledButton(
          onPressed: () {
            if (!kunci.currentState!.validate()) return;
            Navigator.pop(
              ctx,
              Asupan(
                profilId: profilId,
                tanggal: tanggal,
                waktu: waktu,
                kode: 'SENDIRI', // penanda bukan dari data TKPI
                nama: nama.trim(),
                gram: nilai('gram'),
                kkal: nilai('kkal'),
                protein: nilai('protein'),
                lemak: nilai('lemak'),
                karbo: nilai('karbo'),
              ),
            );
          },
          child: const Text('Simpan'),
        ),
      ],
    ),
  );
}

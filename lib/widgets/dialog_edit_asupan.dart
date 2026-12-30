import 'package:flutter/material.dart';
import '../models/asupan.dart';
import '../state/app_state.dart';
import '../utils/helper.dart';
import 'input_dekor.dart';

// Dialog ubah berat makanan. Dipakai di menu Makan (asupan_page.dart).
Future<void> editAsupan(BuildContext context, Asupan a) async {
  var teks = fmtInput(a.gram);
  final gram = await showDialog<double>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(a.nama),
      content: TextFormField(
        initialValue: teks,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: formatAngka,
        decoration: dekorInput('Berat', suffix: 'gram'),
        onChanged: (v) => teks = v,
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
        FilledButton(
          onPressed: () {
            final g = keAngka(teks);
            // Berat di luar 1-2000 gram diabaikan, dialog tetap terbuka
            if (g != null && g >= 1 && g <= 2000) Navigator.pop(ctx, g);
          },
          child: const Text('Simpan'),
        ),
      ],
    ),
  );
  if (gram == null) return;

  // Nilai gizi sebanding dengan berat, jadi cukup dikali perbandingannya
  final r = gram / a.gram;
  await AppState.instance.ubahAsupan(
    Asupan.fromMap({
      ...a.toMap(),
      'gram': gram,
      'kkal': a.kkal * r,
      'protein': a.protein * r,
      'lemak': a.lemak * r,
      'karbo': a.karbo * r,
    }),
  );
}

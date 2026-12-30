import 'package:flutter/material.dart';
import '../models/catatan.dart';
import '../state/app_state.dart';
import '../utils/gizi_anak.dart';
import '../utils/helper.dart';
import 'input_dekor.dart';

// Dialog ubah berat dan tinggi. Dipakai di menu Riwayat (data_page.dart).
Future<void> editCatatan(BuildContext context, Catatan c) async {
  var berat = fmtInput(c.berat);
  var tinggi = fmtInput(c.tinggi);
  final kunci = GlobalKey<FormState>();

  // Batas nilai sama dengan form di menu Hitung
  Widget kolom(String label, String satuan, String awal, double min, double maks,
      void Function(String) simpan) {
    return TextFormField(
      initialValue: awal,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: formatAngka,
      decoration: dekorInput(label, suffix: satuan),
      onChanged: simpan,
      validator: (v) {
        final n = keAngka(v ?? '');
        return (n == null || n < min || n > maks) ? 'Tidak valid' : null;
      },
    );
  }

  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('Ubah catatan ${c.tanggal}'),
      content: Form(
        key: kunci,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            kolom('Berat', 'kg', berat, c.anak ? 10 : 20, c.anak ? 200 : 300,
                (v) => berat = v),
            const SizedBox(height: 12),
            kolom('Tinggi', 'cm', tinggi, c.anak ? 80 : 100, c.anak ? 220 : 250,
                (v) => tinggi = v),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
        FilledButton(
          onPressed: () {
            if (kunci.currentState!.validate()) Navigator.pop(ctx, true);
          },
          child: const Text('Simpan'),
        ),
      ],
    ),
  );
  if (ok != true) return;

  await AppState.instance.ubahCatatan(_hitungUlang(c, keAngka(berat)!, keAngka(tinggi)!));
}

// BMI, kategori, dan kalori dihitung ulang dari berat dan tinggi yang baru
Catatan _hitungUlang(Catatan c, double berat, double tinggi) {
  final data = {...c.toMap(), 'berat': berat, 'tinggi': tinggi};

  if (c.anak) {
    final s = GiziAnak.nilai(
      gender: c.gender,
      bulan: c.usiaBulan!,
      berat: berat,
      tinggiCm: tinggi,
    );
    data.addAll({'bmi': s.bmi, 'kategori': s.kategori, 'zscore': s.zscore});
  } else {
    final bmi = Kalkulator.hitungBmi(berat, tinggi);
    final bmr = Kalkulator.hitungBmr(
      gender: c.gender,
      berat: berat,
      tinggi: tinggi,
      usia: c.usia,
    );
    final faktor = Kalkulator.faktorAktivitas[c.aktivitas] ?? 1.2;
    data.addAll({
      'bmi': bmi,
      'kategori': Kalkulator.kategori(bmi),
      'bmr': bmr.round(),
      'kalori': (bmr * faktor).round(),
    });
  }
  return Catatan.fromMap(data);
}

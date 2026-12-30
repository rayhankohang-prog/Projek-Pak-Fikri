import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/helper.dart';
import '../utils/proyeksi.dart';
import 'bento_card.dart';

// Pilihan durasi, kartu proyeksi, dan progres program.
// Dipakai di menu Program (program_page.dart), hanya untuk Diet dan Bulking.
class ProyeksiProgram extends StatelessWidget {
  final String program;
  final double berat;
  final double tinggi;
  final double kgPerMinggu;
  final double? targetBerat;
  final int? durasi;
  final DateTime? mulai;
  final ValueChanged<int> onDurasi;
  final VoidCallback onMulai;
  // false bila halaman induk sudah menampilkan semua peringatan di satu tempat
  final bool denganPeringatan;

  const ProyeksiProgram({
    super.key,
    required this.program,
    required this.berat,
    required this.tinggi,
    required this.kgPerMinggu,
    required this.targetBerat,
    required this.durasi,
    required this.mulai,
    required this.onDurasi,
    required this.onMulai,
    this.denganPeringatan = true,
  });

  Widget _baris(String label, String nilai) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(
          children: [
            Expanded(child: Text(label, style: TextStyle(color: Palet.redup))),
            Text(nilai, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      );

  // Kartu kuning, gayanya sama dengan peringatan di menu Program
  Widget _peringatan(String teks) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: BentoCard(
          color: Palet.peringatanLatar,
          borderColor: const Color(0xFFF59E0B),
          child: Text(teks, style: TextStyle(color: Palet.peringatanTeks)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final d = durasi;
    final hasil = d == null
        ? null
        : Kalkulator.hitungProyeksi(
            beratSekarang: berat,
            tinggiCm: tinggi,
            program: program,
            kgPerMinggu: kgPerMinggu,
            minggu: d,
            targetBerat: targetBerat,
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 14),
        const Text('Durasi program', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final e in pilihanDurasi.entries)
              ChoiceChip(
                label: Text(e.value),
                selected: d == e.key,
                onSelected: (_) => onDurasi(e.key),
              ),
          ],
        ),
        if (hasil != null) ..._isi(d!, hasil),
      ],
    );
  }

  List<Widget> _isi(int d, HasilProyeksi h) {
    final awal = mulai ?? DateTime.now();
    final selesai = DateTime(awal.year, awal.month, awal.day + h.minggu * 7);
    final total = d > maksMingguTahap ? maksMingguTahap : d;
    final ke = mulai == null ? 0 : mingguBerjalan(mulai!, DateTime.now());
    final tanda = h.perubahanKg > 0 ? '+' : '';
    final keTarget = h.mingguKeTarget;

    return [
      const SizedBox(height: 12),
      BentoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              d > maksMingguTahap ? 'Proyeksi tahap 1 dari 2' : 'Proyeksi',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            _baris('Berat akhir', '${fmt1(h.beratAkhir)} kg'),
            _baris('Perubahan berat', '$tanda${fmt1(h.perubahanKg)} kg'),
            _baris('BMI akhir', fmt1(h.bmiAkhir)),
            _baris('Perkiraan selesai', h.minggu == 0 ? '-' : formatTanggal(selesai)),
            if (d > maksMingguTahap)
              const Padding(
                padding: EdgeInsets.only(top: 10),
                child: Text('Di akhir tahap 1, evaluasi dulu sebelum lanjut ke tahap 2.'),
              ),
            // Angka minggunya ada di kartu "Menuju target"; di sini hanya hubungannya dengan durasi
            if (keTarget != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(keTarget <= h.minggu
                    ? 'Target berat tercapai dalam durasi ini.'
                    : keTarget > maksMingguTahap
                        ? 'Target butuh lebih dari satu tahap (24 minggu). Evaluasi di akhir tahap sebelum lanjut.'
                        : 'Target belum tercapai dalam durasi ini. Pilih durasi yang lebih panjang.'),
              ),
          ],
        ),
      ),
      if (denganPeringatan) for (final w in h.peringatan) _peringatan(w),
      const SizedBox(height: 12),
      if (mulai == null)
        FilledButton(onPressed: onMulai, child: const Text('Mulai program hari ini'))
      else ...[
        Text(ke > total
            ? 'Tahap $total minggu sudah selesai. Catat berat lalu evaluasi.'
            : 'Minggu ke-$ke dari $total'),
        const SizedBox(height: 6),
        LinearProgressIndicator(value: (ke / total).clamp(0.0, 1.0).toDouble()),
        TextButton(onPressed: onMulai, child: const Text('Mulai ulang dari hari ini')),
      ],
      const SizedBox(height: 8),
      Text(
        'Proyeksi hanya perkiraan kasar (1 kg ≈ 7.700 kkal) dan makin kurang akurat untuk jangka panjang. Catat berat lagi tiap 2-4 minggu agar target dihitung ulang.',
        style: TextStyle(fontSize: 11, color: Palet.redup),
      ),
    ];
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/catatan.dart';
import '../state/app_state.dart';
import '../utils/gizi_anak.dart';
import '../utils/helper.dart';
import '../widgets/bento_card.dart';
import '../widgets/dialog_edit_catatan.dart';
import '../widgets/grafik_tren.dart';
import '../widgets/hover_card.dart';
import '../widgets/kategori_chip.dart';
import '../widgets/parallax_header.dart';
import '../widgets/skeleton.dart';
import '../widgets/transisi_muncul.dart';
import '../theme/app_theme.dart';

// Halaman riwayat catatan milik profil yang sedang aktif
class DataPage extends StatefulWidget {
  const DataPage({super.key});

  @override
  State<DataPage> createState() => _DataPageState();
}

class _DataPageState extends State<DataPage> {
  String _filter = 'Semua';

  Future<void> _hapus(Catatan c) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus catatan?'),
        content: Text('Catatan tanggal ${c.tanggal} akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true && c.id != null) {
      await AppState.instance.hapusCatatan(c.id!);
    }
  }

  // Ringkasan dalam susunan bento
  Widget _ringkasan(List<Catatan> semua, bool anak) {
    final kosong = semua.isEmpty;
    final cs = Theme.of(context).colorScheme;

    String rata = '-';
    if (!kosong) {
      rata = fmt1(semua.map((c) => c.bmi).reduce((a, b) => a + b) / semua.length);
    }

    // semua[0] = terbaru, semua.last = paling awal
    String perubahan = '-';
    String perubahanSub = 'butuh 2 catatan';
    if (semua.length >= 2) {
      final selisih = semua.first.berat - semua.last.berat;
      perubahan = '${selisih > 0 ? '+' : ''}${fmt1(selisih)} kg';
      perubahanSub = 'sejak ${semua.last.tanggal}';
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Column(
        children: [
          SizedBox(
            height: 176,
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: BentoStat(
                    icon: Icons.monitor_weight_outlined,
                    label: anak ? 'IMT terbaru' : 'BMI terbaru',
                    value: kosong ? '-' : fmt1(semua.first.bmi),
                    sub: kosong ? null : semua.first.kategori,
                    color: cs.primary,
                    textColor: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: Column(
                    children: [
                      Expanded(
                        child: BentoStat(
                          icon: Icons.list_alt,
                          label: 'Total catatan',
                          value: '${semua.length}',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: BentoStat(
                          icon: Icons.analytics_outlined,
                          label: anak ? 'Rata-rata IMT' : 'Rata-rata BMI',
                          value: rata,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 100,
            child: Row(
              children: [
                Expanded(
                  child: BentoStat(
                    icon: Icons.swap_vert,
                    label: 'Perubahan berat',
                    value: perubahan,
                    sub: perubahanSub,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: (!kosong && semua.first.anak)
                      ? BentoStat(
                          icon: Icons.fact_check_outlined,
                          label: 'Status terbaru',
                          value: semua.first.kategori,
                          sub: 'z-score ${fmtZ(semua.first.zscore ?? 0)}',
                        )
                      : BentoStat(
                          icon: Icons.local_fire_department_outlined,
                          label: 'Kalori terbaru',
                          value: kosong ? '-' : '${fmtInt(semua.first.kalori)} kkal',
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _barisFilter(List<String> pilihan, String aktifFilter) {
    return ListView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      children: pilihan.map((p) {
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ChoiceChip(
            label: Text(p),
            selected: aktifFilter == p,
            onSelected: (_) => setState(() => _filter = p),
          ),
        );
      }).toList(),
    );
  }

  Widget _item(Catatan c) {
    final warna = warnaKategori(c.kategori);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: HoverCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: warna.withAlpha(28),
                shape: BoxShape.circle,
              ),
              child: Text(
                fmt1(c.bmi),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: warna,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    c.tanggal,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${fmt1(c.berat)} kg · ${fmt1(c.tinggi)} cm',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    c.anak
                        ? 'z-score ${fmtZ(c.zscore ?? 0)} · ${GiziAnak.labelUsia(c.usiaBulan ?? 0)}'
                        : '${fmtInt(c.kalori)} kkal/hari · aktivitas ${c.aktivitas.toLowerCase()}',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: Palet.redup,
                    ),
                  ),
                  const SizedBox(height: 8),
                  KategoriChip(c.kategori),
                ],
              ),
            ),
            IconButton(
              onPressed: () => editCatatan(context, c),
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Ubah',
            ),
            IconButton(
              onPressed: () => _hapus(c),
              icon: const Icon(Icons.delete_outline),
              color: const Color(0xFFDC2626),
              tooltip: 'Hapus',
            ),
          ],
        ),
      ),
    );
  }

  Widget _kosong(bool belumAdaCatatan, String filter) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 56, 32, 130),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withAlpha(24),
              shape: BoxShape.circle,
            ),
            child: Icon(
              belumAdaCatatan ? Icons.edit_note : Icons.filter_alt_off_outlined,
              size: 34,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            belumAdaCatatan ? 'Belum ada catatan' : 'Tidak ada catatan $filter',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            belumAdaCatatan
                ? 'Catat berat badan di menu Hitung, dan riwayat serta grafik perkembangan akan muncul di sini.'
                : 'Coba pilih kategori lain pada filter di atas.',
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              height: 1.5,
              color: Palet.redup,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _isiSliver(List<Catatan> semua, bool memuat, String filter) {
    if (memuat) return [const SliverToBoxAdapter(child: SkeletonList(count: 4))];

    final tampil = filter == 'Semua'
        ? semua
        : semua.where((c) => c.kategori == filter).toList();

    if (tampil.isEmpty) {
      return [SliverToBoxAdapter(child: _kosong(semua.isEmpty, filter))];
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 130),
        sliver: SliverList.builder(
          itemCount: tampil.length,
          itemBuilder: (context, i) => _item(tampil[i]),
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppState.instance,
      builder: (context, _) {
        final s = AppState.instance;
        final nama = s.aktif?.nama ?? '';
        final anak = s.aktif?.anak ?? false;
        final pilihan = anak
            ? ['Semua', 'Gizi buruk', 'Gizi kurang', 'Gizi baik', 'Gizi lebih', 'Obesitas']
            : ['Semua', 'Kurus', 'Normal', 'Gemuk', 'Obesitas'];
        final filter = pilihan.contains(_filter) ? _filter : 'Semua';
        return CustomScrollView(
          primary: false,
          slivers: [
            ParallaxHeader(
              title: 'Riwayat',
              subtitle: anak
                  ? 'Catatan status gizi milik $nama'
                  : 'Catatan BMI dan kalori milik $nama',
            ),
            SliverToBoxAdapter(
              // Skeleton memudar, ringkasan muncul dengan fade + naik + membesar
              // halus (sama dengan perpindahan skeleton di Latihan 7.2).
              child: TransisiMuncul(
                tampilSkeleton: s.memuat,
                penuh: false,
                skeleton: const SkeletonStats(),
                isi: _ringkasan(s.catatan, anak),
              ),
            ),
            if (!s.memuat && s.catatan.length >= 2)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                sliver: SliverToBoxAdapter(child: GrafikTren(catatan: s.catatan)),
              ),
            // bagian yang menempel (pinned): filter kategori
            SliverPersistentHeader(
              pinned: true,
              delegate: _FilterHeader(_barisFilter(pilihan, filter)),
            ),
            ..._isiSliver(s.catatan, s.memuat, filter),
          ],
        );
      },
    );
  }
}

class _FilterHeader extends SliverPersistentHeaderDelegate {
  final Widget child;
  _FilterHeader(this.child);

  @override
  double get minExtent => 56;

  @override
  double get maxExtent => 56;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Palet.latar,
      alignment: Alignment.centerLeft,
      child: child,
    );
  }

  @override
  bool shouldRebuild(covariant _FilterHeader oldDelegate) => true;
}

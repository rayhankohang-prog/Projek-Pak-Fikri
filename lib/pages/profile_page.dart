import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/profil.dart';
import '../state/app_state.dart';
import '../utils/helper.dart';
import '../widgets/kartu_cadangan.dart';
import '../widgets/bento_card.dart';
import '../widgets/parallax_header.dart';
import 'about_page.dart';
import 'profile_form_page.dart';
import '../theme/app_theme.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Widget _judul(String teks) {
    return Text(
      teks,
      style: GoogleFonts.plusJakartaSans(fontSize: 17, fontWeight: FontWeight.w800),
    );
  }

  String _ringkasProgram(Profil p) {
    if (p.anak) return 'Mode anak · IMT menurut umur';
    if (p.program == 'Pertahankan') return 'Pertahankan berat badan';
    final target = p.targetBerat == null ? '' : ' · target ${fmt1(p.targetBerat!)} kg';
    return '${p.program} ${p.intensitas.toLowerCase()}$target';
  }

  Future<void> _hapus(BuildContext context, Profil p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus profil?'),
        content: Text('Profil ${p.nama} beserta seluruh riwayatnya akan dihapus.'),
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
    if (ok == true) await AppState.instance.hapusProfil(p);
  }

  Widget _kartuAktif(BuildContext context, Profil p, bool bisaHapus) {
    final cs = Theme.of(context).colorScheme;
    return BentoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: cs.primary,
                child: Text(
                  inisial(p.nama),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.nama,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${p.gender} · ${p.labelUsia} · ${fmt1(p.tinggi)} cm',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: cs.primary,
                      ),
                    ),
                    Text(
                      p.anak
                          ? 'Penilaian status gizi anak'
                          : 'Aktivitas ${p.aktivitas.toLowerCase()}',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: Palet.redup,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => ProfileFormPage(edit: p)),
                  );
                },
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('Ubah'),
              ),
              const SizedBox(width: 8),
              if (bisaHapus)
                TextButton.icon(
                  onPressed: () => _hapus(context, p),
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('Hapus'),
                  style: TextButton.styleFrom(foregroundColor: const Color(0xFFDC2626)),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _barisAnggota(BuildContext context, Profil p, bool aktif) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => AppState.instance.pilihProfil(p),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: aktif ? cs.primary.withAlpha(22) : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: aktif ? cs.primary : Palet.tepi,
            ),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: aktif ? cs.primary : Palet.samar,
                child: Text(
                  inisial(p.nama),
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.nama,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      _ringkasProgram(p),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        color: Palet.redup,
                      ),
                    ),
                  ],
                ),
              ),
              if (aktif) Icon(Icons.check_circle, color: cs.primary),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppState.instance,
      builder: (context, _) {
        final s = AppState.instance;
        final aktif = s.aktif;
        return CustomScrollView(
          primary: false,
          slivers: [
            const ParallaxHeader(
              title: 'Profil',
              subtitle: 'Kelola profil keluarga dan informasi aplikasi',
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 130),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (aktif != null) ...[
                      _kartuAktif(context, aktif, s.profil.length > 1),
                      const SizedBox(height: 12),
                      BentoCard(
                        child: Row(
                          children: [
                            Icon(Icons.track_changes, color: Palet.redup),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    aktif.anak ? 'Mode penilaian' : 'Program aktif',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      color: Palet.redup,
                                    ),
                                  ),
                                  Text(
                                    _ringkasProgram(aktif),
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    BentoCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _judul('Anggota keluarga'),
                          const SizedBox(height: 12),
                          for (final p in s.profil)
                            _barisAnggota(context, p, p.id == aktif?.id),
                          const SizedBox(height: 4),
                          OutlinedButton.icon(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const ProfileFormPage(),
                                ),
                              );
                            },
                            icon: const Icon(Icons.person_add_alt_1_outlined, size: 18),
                            label: const Text('Tambah anggota'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    BentoCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.brightness_6_outlined, color: Palet.redup),
                              const SizedBox(width: 12),
                              Text(
                                'Tampilan',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: SegmentedButton<ThemeMode>(
                              showSelectedIcon: false,
                              segments: const [
                                ButtonSegment(
                                  value: ThemeMode.system,
                                  label: Text('Sistem'),
                                ),
                                ButtonSegment(
                                  value: ThemeMode.light,
                                  label: Text('Terang'),
                                ),
                                ButtonSegment(
                                  value: ThemeMode.dark,
                                  label: Text('Gelap'),
                                ),
                              ],
                              selected: {s.tema},
                              onSelectionChanged: (pilihan) {
                                AppState.instance.ubahTema(pilihan.first);
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    const KartuCadangan(),
                    const SizedBox(height: 12),
                    InkWell(
                      borderRadius: BorderRadius.circular(22),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const AboutPage()),
                        );
                      },
                      child: BentoCard(
                        child: Row(
                          children: [
                            Icon(Icons.info_outline, color: Palet.redup),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Tentang aplikasi',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    'Rumus, sumber data, dan pengembang',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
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
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

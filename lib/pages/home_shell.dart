import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../widgets/animasi_grafik.dart';
import '../widgets/glass_nav_bar.dart';
import '../widgets/tombol_chat.dart';
import 'asupan_page.dart';
import 'beranda_page.dart';
import 'data_page.dart';
import 'profile_page.dart';
import 'program_page.dart';
import 'saran_anak_page.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  // Menu terakhir diingat, supaya tidak kembali ke menu pertama saat tema berganti
  static int _indexTerakhir = 0;
  int _index = _indexTerakhir;

  void _ke(int i) {
    // Semua halaman tetap hidup di IndexedStack, jadi animasi grafik harus
    // dipicu manual tiap kali pengguna berpindah menu (seperti Latihan 7.2).
    if (i != _index) PemicuGrafik.putarUlang();
    _indexTerakhir = i;
    setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppState.instance,
      builder: (context, _) {
        // Menu ketiga: Program untuk dewasa, Saran untuk anak
        final anak = AppState.instance.aktif?.anak ?? false;
        final halaman = [
          BerandaPage(onLanjutProgram: () => _ke(2)),
          const DataPage(),
          anak
              ? SaranAnakPage(onKeHitung: () => _ke(0))
              : ProgramPage(onKeHitung: () => _ke(0)),
          const AsupanPage(),
          const ProfilePage(),
        ];

        return Scaffold(
          extendBody: true,
          // Tombol chat melayang di atas semua menu, disembunyikan saat keyboard muncul
          body: Builder(
            builder: (context) => Stack(
              children: [
                Positioned.fill(child: IndexedStack(index: _index, children: halaman)),
                if (AppState.instance.aktif != null &&
                    MediaQuery.of(context).viewInsets.bottom == 0)
                  const Positioned.fill(child: TombolChat()),
              ],
            ),
          ),
          bottomNavigationBar: GlassNavBar(
            index: _index,
            onTap: _ke,
            items: [
              const GlassNavItem(Icons.calculate_outlined, 'Hitung'),
              const GlassNavItem(Icons.history, 'Riwayat'),
              anak
                  ? const GlassNavItem(Icons.favorite_border, 'Saran')
                  : const GlassNavItem(Icons.track_changes, 'Program'),
              const GlassNavItem(Icons.restaurant_menu, 'Makan'),
              const GlassNavItem(Icons.person_outline, 'Profil'),
            ],
          ),
        );
      },
    );
  }
}

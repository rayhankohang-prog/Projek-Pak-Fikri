import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../widgets/glass_nav_bar.dart';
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
  int _index = 0;

  void _ke(int i) => setState(() => _index = i);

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
          const ProfilePage(),
        ];

        return Scaffold(
          extendBody: true,
          body: IndexedStack(index: _index, children: halaman),
          bottomNavigationBar: GlassNavBar(
            index: _index,
            onTap: _ke,
            items: [
              const GlassNavItem(Icons.calculate_outlined, 'Hitung'),
              const GlassNavItem(Icons.history, 'Riwayat'),
              anak
                  ? const GlassNavItem(Icons.favorite_border, 'Saran')
                  : const GlassNavItem(Icons.track_changes, 'Program'),
              const GlassNavItem(Icons.person_outline, 'Profil'),
            ],
          ),
        );
      },
    );
  }
}

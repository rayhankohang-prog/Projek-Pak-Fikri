import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'chat/mesin_hibrid.dart';
import 'pages/home_shell.dart';
import 'pages/welcome_page.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppState.instance.init();
  await _muatKunci();
  runApp(const MyApp());
}

// Membaca kunci Gemini. Bila gagal, chat tetap jalan dengan data lokal.
Future<void> _muatKunci() async {
  try {
    final isi = jsonDecode(await rootBundle.loadString('kunci.json'));
    final kunci = (isi['GEMINI_API_KEY'] as String? ?? '').trim();
    if (kunci.isNotEmpty) MesinHibrid.kunciBawaan = kunci;
  } catch (e) {
    debugPrint('kunci.json tidak terbaca: $e');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Pengaturan tema ikut berubah saat pengguna memilih terang/gelap
    return AnimatedBuilder(
      animation: AppState.instance,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Pantau BMI',
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: AppState.instance.tema,
          // Kalender dan dialog bawaan memakai bahasa Indonesia
          locale: const Locale('id'),
          supportedLocales: const [Locale('id'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          // Tata letak bento memakai tinggi tetap, jadi ukuran huruf sistem dibatasi
          // agar teks tidak meluber pada pengaturan huruf sangat besar.
          builder: (context, child) {
            final mq = MediaQuery.of(context);
            final mode = AppState.instance.tema;
            final gelap = mode == ThemeMode.dark ||
                (mode == ThemeMode.system &&
                    mq.platformBrightness == Brightness.dark);
            // Warna kustom (Palet) dibaca saat widget dibangun, jadi seluruh
            // tampilan dibangun ulang ketika mode berganti.
            Palet.gelap = gelap;
            return KeyedSubtree(
              key: ValueKey(gelap),
              child: MediaQuery(
                data: mq.copyWith(
                  textScaler:
                      mq.textScaler.clamp(minScaleFactor: 0.9, maxScaleFactor: 1.15),
                ),
                child: child ?? const SizedBox.shrink(),
              ),
            );
          },
          // Pertama kali dibuka: halaman welcome. Setelah profil dibuat: halaman utama.
          home: AnimatedBuilder(
            animation: AppState.instance,
            builder: (context, _) {
              return AppState.instance.onboarded
                  ? const HomeShell()
                  : const WelcomePage();
            },
          ),
        );
      },
    );
  }
}

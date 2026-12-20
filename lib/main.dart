import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'pages/home_shell.dart';
import 'pages/welcome_page.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppState.instance.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pantau BMI',
      theme: AppTheme.light(),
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
        return MediaQuery(
          data: mq.copyWith(
            textScaler: mq.textScaler.clamp(minScaleFactor: 0.9, maxScaleFactor: 1.15),
          ),
          child: child ?? const SizedBox.shrink(),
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
  }
}

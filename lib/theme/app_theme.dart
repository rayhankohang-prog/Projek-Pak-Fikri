import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

// Warna dasar aplikasi, dipakai bersama oleh tema dan widget
class AppColors {
  AppColors._();
  static const primary = Color(0xFF0E8A73);
  static const primaryDark = Color(0xFF0B5D4F);
  static const deep = Color(0xFF063D34);
  static const background = Color(0xFFF4F7F6);
  static const border = Color(0xFFE3E8E7);
  static const ink = Color(0xFF1F2A2E);
  static const mint = Color(0xFFEAF6F3);
  static const mintBorder = Color(0xFFCBE7E0);
}

// Warna yang berubah mengikuti mode terang/gelap. Nilai [gelap] diatur satu kali
// di main.dart sebelum halaman digambar, jadi widget cukup memakai Palet.xxx.
class Palet {
  Palet._();
  static bool gelap = false;

  static Color get latar =>
      gelap ? const Color(0xFF0E1513) : AppColors.background;
  static Color get permukaan => gelap ? const Color(0xFF17211E) : Colors.white;
  static Color get segmen =>
      gelap ? const Color(0xFF22302C) : const Color(0xFFEEF2F1);
  static Color get tepi => gelap ? const Color(0xFF2A3A35) : AppColors.border;
  static Color get teks => gelap ? const Color(0xFFE6EEEB) : AppColors.ink;
  static Color get redup => gelap ? const Color(0xFFA7B6B1) : Colors.black54;
  static Color get samar => gelap ? const Color(0xFF7D8E89) : Colors.black45;
  static Color get mint => gelap ? const Color(0xFF14302B) : AppColors.mint;
  static Color get mintTepi =>
      gelap ? const Color(0xFF244F47) : AppColors.mintBorder;
  static Color get aksen =>
      gelap ? const Color(0xFF6FD3BC) : AppColors.primaryDark;
  static Color get peringatanLatar =>
      gelap ? const Color(0xFF38300F) : const Color(0xFFFFF7E6);
  static Color get peringatanTeks =>
      gelap ? const Color(0xFFF6D58E) : const Color(0xFF7C4A03);
  static Color get shimmerGelap =>
      gelap ? const Color(0xFF22302C) : const Color(0xFFE3E8E7);
  static Color get shimmerTerang =>
      gelap ? const Color(0xFF2E403B) : const Color(0xFFF8FAFA);
}

class AppTheme {
  AppTheme._();

  static ThemeData light() => _bangun(Brightness.light);
  static ThemeData dark() => _bangun(Brightness.dark);

  static ThemeData _bangun(Brightness kecerahan) {
    final gelap = kecerahan == Brightness.dark;
    final permukaan = gelap ? const Color(0xFF17211E) : Colors.white;
    final latar = gelap ? const Color(0xFF0E1513) : AppColors.background;
    final tepi = gelap ? const Color(0xFF2A3A35) : AppColors.border;
    final ink = gelap ? const Color(0xFFE6EEEB) : AppColors.ink;
    final isi = gelap ? const Color(0xFFD3DEDA) : Colors.black87;
    final aksen = gelap ? const Color(0xFF6FD3BC) : AppColors.primaryDark;
    final tepiMint = gelap ? const Color(0xFF244F47) : AppColors.mintBorder;

    final skema = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: kecerahan,
      primary: AppColors.primary,
      surface: permukaan,
    );
    final base = ThemeData(
      useMaterial3: true,
      brightness: kecerahan,
      colorScheme: skema,
      scaffoldBackgroundColor: latar,
    );
    final teks = GoogleFonts.plusJakartaSansTextTheme(base.textTheme).apply(
      bodyColor: ink,
      displayColor: ink,
    );
    final bentuk14 = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));

    return base.copyWith(
      textTheme: teks,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        // AppBar transparan, jadi warna ikon jam dan baterai diatur sendiri
        systemOverlayStyle:
            gelap ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: ink,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 46),
          shape: bentuk14,
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 44),
          shape: bentuk14,
          foregroundColor: aksen,
          side: BorderSide(color: tepiMint),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: bentuk14,
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: permukaan,
        selectedColor: AppColors.primary.withAlpha(gelap ? 70 : 30),
        checkmarkColor: aksen,
        side: BorderSide(color: tepi),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        labelStyle: GoogleFonts.plusJakartaSans(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: ink,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: gelap ? const Color(0xFF244F47) : AppColors.deep,
        contentTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: permukaan,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: ink,
        ),
        contentTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 14,
          height: 1.5,
          color: isi,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: permukaan,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: permukaan,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: permukaan,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      dividerTheme: DividerThemeData(color: tepi, space: 1),
    );
  }
}

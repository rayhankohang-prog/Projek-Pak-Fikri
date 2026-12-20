import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

// Kolom angka: hanya angka, koma, dan titik
final List<TextInputFormatter> formatAngka = [
  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
  LengthLimitingTextInputFormatter(6),
];

InputDecoration dekorInput(
  String label, {
  String? suffix,
  IconData? icon,
  String? hint,
}) {
  OutlineInputBorder garis(Color warna, [double lebar = 1]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: warna, width: lebar),
    );
  }

  return InputDecoration(
    labelText: label,
    hintText: hint,
    suffixText: suffix,
    prefixIcon: icon == null ? null : Icon(icon, size: 20),
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
    border: garis(AppColors.border),
    enabledBorder: garis(AppColors.border),
    focusedBorder: garis(AppColors.primary, 1.8),
    errorBorder: garis(const Color(0xFFDC2626)),
    focusedErrorBorder: garis(const Color(0xFFDC2626), 1.8),
  );
}

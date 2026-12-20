import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'profile_form_page.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  // Muncul perlahan dari bawah, dengan jeda berbeda untuk tiap bagian
  Widget _muncul(int urutan, Widget child) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 500 + urutan * 120),
      curve: Curves.easeOutCubic,
      child: child,
      builder: (context, v, child) {
        return Opacity(
          opacity: v,
          child: Transform.translate(offset: Offset(0, 24 * (1 - v)), child: child),
        );
      },
    );
  }

  Widget _fitur(IconData icon, String teks) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(36),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withAlpha(70)),
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              teks,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _lingkaran(double ukuran, int alpha) {
    return Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withAlpha(alpha),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tinggi = MediaQuery.of(context).size.height;
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0E8A73), Color(0xFF063D34)],
          ),
        ),
        child: Stack(
          children: [
            Positioned(right: -60, top: -40, child: _lingkaran(240, 24)),
            Positioned(left: -80, bottom: 120, child: _lingkaran(260, 18)),
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(28, 24, 28, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: tinggi * 0.08),
                    _muncul(0, Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(40),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.white.withAlpha(90)),
                      ),
                      child: const Icon(
                        Icons.monitor_heart_outlined,
                        color: Colors.white,
                        size: 38,
                      ),
                    )),
                    const SizedBox(height: 28),
                    _muncul(1, Text(
                      'Selamat datang di\nPantau BMI',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 34,
                        height: 1.15,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    )),
                    const SizedBox(height: 14),
                    _muncul(2, Text(
                      'Hitung BMI dan kebutuhan kalori dewasa dengan program diet atau bulking yang aman, serta pantau status gizi anak usia sekolah dan remaja.',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        height: 1.5,
                        color: Colors.white.withAlpha(215),
                      ),
                    )),
                    SizedBox(height: tinggi * 0.05),
                    _muncul(3, Column(children: [
                      _fitur(Icons.family_restroom_outlined,
                          'Profil untuk diri sendiri dan anggota keluarga'),
                      _fitur(Icons.flag_outlined,
                          'Program diet dan bulking dewasa dengan batas aman'),
                      _fitur(Icons.child_care,
                          'Status gizi anak menurut standar Kemenkes dan WHO'),
                      _fitur(Icons.history,
                          'Riwayat tersimpan di perangkatmu'),
                    ])),
                    const SizedBox(height: 24),
                    _muncul(4, SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF0B5D4F),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  const ProfileFormPage(pertama: true),
                            ),
                          );
                        },
                        child: Text(
                          'Mulai',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    )),
                    const SizedBox(height: 14),
                    Center(
                      child: Text(
                        'Untuk dewasa (18+) dan anak 5-17 tahun. Balita belum didukung. Bukan pengganti saran tenaga kesehatan.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          color: Colors.white.withAlpha(170),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

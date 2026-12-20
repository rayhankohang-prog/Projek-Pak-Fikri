import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/bento_card.dart';
import '../theme/app_theme.dart';

// Halaman "Tentang aplikasi": rumus, standar, sumber data, dan pengembang
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  Widget _judul(String teks) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        teks,
        style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w800),
      ),
    );
  }

  Widget _baris(String teks) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        teks,
        style: GoogleFonts.plusJakartaSans(fontSize: 13, height: 1.5, color: Palet.teks),
      ),
    );
  }

  Widget _kartu(String judul, List<String> isi) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: BentoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _judul(judul),
            for (final b in isi) _baris(b),
          ],
        ),
      ),
    );
  }

  Widget _pengembang(String nama, String nim) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              nama,
              style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
          Text(
            nim,
            style: GoogleFonts.plusJakartaSans(fontSize: 12, color: Palet.redup),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Tentang aplikasi',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: BentoCard(
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: cs.primary,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Icon(
                        Icons.monitor_heart_outlined,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pantau BMI',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'Versi 1.1.0',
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
              ),
            ),
            _kartu('Mode Dewasa (18 tahun ke atas)', const [
              'BMI = berat (kg) ÷ tinggi (m)². Kurus < 18,5, Normal 18,5 sampai < 25, Gemuk 25 sampai < 30, Obesitas ≥ 30.',
              'BMR dihitung dengan persamaan Mifflin-St Jeor. Kalori harian = BMR × faktor aktivitas (1,2 / 1,375 / 1,55 / 1,725).',
              'Program: ±250 kkal (ringan) atau ±500 kkal (sedang) dari kalori harian. Perkiraan perubahan berat memakai patokan 1 kg ≈ 7.700 kkal.',
              'Batas aman: target diet tidak di bawah BMR, dan ada peringatan bila program tidak cocok dengan kategori BMI atau lajunya lebih dari 1 kg per minggu.',
            ]),
            _kartu('Mode Anak (5-17 tahun)', const [
              'Status gizi dinilai dengan IMT menurut umur (IMT/U) berupa z-score, memakai WHO Reference 2007 dan kategori Permenkes No. 2 Tahun 2020.',
              'Gizi buruk < -3 SD · Gizi kurang -3 sampai < -2 SD · Gizi baik -2 sampai +1 SD · Gizi lebih > +1 sampai +2 SD · Obesitas > +2 SD.',
              'Tidak ada program diet, bulking, atau target kalori untuk anak. Balita (di bawah 5 tahun) belum didukung.',
            ]),
            _kartu('Asisten Gizi', const [
              'Berbasis aturan dan berjalan tanpa internet. Jawabannya disusun dari data TKPI Kemenkes dan pedoman Isi Piringku.',
              'Tidak memberi saran obat, suplemen, atau penyakit tertentu. Versi AI daring menyusul.',
            ]),
            _kartu('Sumber data', const [
              'Tabel referensi IMT menurut umur: WHO, dari paket anthroplus (lisensi GPL-3.0 atau lebih baru).',
              'Kategori status gizi anak: Permenkes No. 2 Tahun 2020 tentang Standar Antropometri Anak.',
              'Nilai gizi makanan: Tabel Komposisi Pangan Indonesia (TKPI), Kementerian Kesehatan RI.',
              'Pedoman makan: Isi Piringku, Kementerian Kesehatan RI.',
            ]),
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: BentoCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _judul('Pengembang'),
                    _pengembang('Naufal Agung Hanggara', 'A22.2025.03096'),
                    _pengembang('Rayhan Luthfi Al Hakim', 'A22.2025.03090'),
                    _pengembang('Arhamna Danar Musyaffa', 'A22.2025.03099'),
                    const SizedBox(height: 4),
                    Text(
                      'D3 Teknik Informatika, Universitas Dian Nuswantoro',
                      style: GoogleFonts.plusJakartaSans(fontSize: 12, color: Palet.redup),
                    ),
                  ],
                ),
              ),
            ),
            Text(
              'Aplikasi ini hanya alat bantu pencatatan dan informasi gizi umum, bukan pengganti saran tenaga kesehatan.',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontStyle: FontStyle.italic,
                color: Palet.samar,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Data pangan terpilih untuk asisten gizi.
// Nilai gizi per 100 gram bahan (energi dalam kkal; protein, lemak, karbohidrat dalam gram)
// berasal dari Tabel Komposisi Pangan Indonesia (TKPI) Kementerian Kesehatan RI.
// Sumber transkripsi: github.com/mikhakhaldea/tkpisqlite (lisensi MIT), yang diambil dari PDF TKPI.
// Nilainya sudah dicocokkan dengan angka TKPI yang dikutip sumber lain (tempe, telur, ikan patin,
// kacang hijau, roti putih) dan dicek konsistensi energinya terhadap protein, lemak, dan karbohidrat.
// Berat porsi (porsi, maks) adalah perkiraan untuk menyusun contoh menu, bukan bagian dari TKPI.

class Pangan {
  final String kode;
  final String nama;
  // pokok, hewani, nabati, sayur, buah, susu, camilan
  final String kelompok;
  final double kkal;
  final double protein;
  final double lemak;
  final double karbo;
  final int porsi; // gram, porsi standar untuk contoh menu
  final int maks; // gram, batas atas saat porsi disesuaikan dengan target kalori
  final String cara; // saran pengolahan

  const Pangan({
    required this.kode,
    required this.nama,
    required this.kelompok,
    required this.kkal,
    required this.protein,
    required this.lemak,
    required this.karbo,
    required this.porsi,
    required this.maks,
    required this.cara,
  });

  double kkalUntuk(num gram) => kkal * gram / 100;
}

const List<Pangan> daftarPangan = [
  Pangan(kode: 'AP001', nama: 'Nasi putih', kelompok: 'pokok', kkal: 180.0, protein: 3.0, lemak: 0.3, karbo: 39.8, porsi: 150, maks: 400, cara: ''),
  Pangan(kode: 'AP005', nama: 'Nasi beras merah', kelompok: 'pokok', kkal: 149.0, protein: 2.8, lemak: 0.4, karbo: 32.5, porsi: 150, maks: 400, cara: ''),
  Pangan(kode: 'BP011', nama: 'Ubi jalar kuning, kukus', kelompok: 'pokok', kkal: 100.0, protein: 0.7, lemak: 0.3, karbo: 23.8, porsi: 150, maks: 350, cara: ''),
  Pangan(kode: 'BP008', nama: 'Singkong kukus', kelompok: 'pokok', kkal: 153.0, protein: 1.2, lemak: 0.3, karbo: 36.4, porsi: 100, maks: 300, cara: ''),
  Pangan(kode: 'AP010', nama: 'Jagung kuning muda, rebus', kelompok: 'pokok', kkal: 142.0, protein: 5.0, lemak: 0.7, karbo: 30.3, porsi: 150, maks: 300, cara: ''),
  Pangan(kode: 'AP024', nama: 'Roti putih', kelompok: 'pokok', kkal: 248.0, protein: 8.0, lemak: 1.2, karbo: 50.0, porsi: 50, maks: 150, cara: ''),
  Pangan(kode: 'BR013', nama: 'Kentang', kelompok: 'pokok', kkal: 62.0, protein: 2.1, lemak: 0.2, karbo: 13.5, porsi: 150, maks: 400, cara: 'direbus'),
  Pangan(kode: 'HR002', nama: 'Telur ayam', kelompok: 'hewani', kkal: 154.0, protein: 12.4, lemak: 10.8, karbo: 0.7, porsi: 55, maks: 120, cara: 'direbus'),
  Pangan(kode: 'GR007', nama: 'Ikan bandeng', kelompok: 'hewani', kkal: 123.0, protein: 20.0, lemak: 4.8, karbo: 0.0, porsi: 80, maks: 150, cara: 'dikukus atau dipanggang'),
  Pangan(kode: 'GR053', nama: 'Ikan patin', kelompok: 'hewani', kkal: 132.0, protein: 17.0, lemak: 6.6, karbo: 1.1, porsi: 80, maks: 150, cara: 'dikukus atau dipanggang'),
  Pangan(kode: 'GR030', nama: 'Ikan kakap', kelompok: 'hewani', kkal: 92.0, protein: 20.0, lemak: 0.7, karbo: 0.0, porsi: 80, maks: 150, cara: 'dikukus atau dipanggang'),
  Pangan(kode: 'GR046', nama: 'Ikan mas', kelompok: 'hewani', kkal: 86.0, protein: 16.0, lemak: 2.0, karbo: 0.0, porsi: 80, maks: 150, cara: 'dikukus atau dipanggang'),
  Pangan(kode: 'GR084', nama: 'Udang', kelompok: 'hewani', kkal: 91.0, protein: 21.0, lemak: 0.2, karbo: 0.1, porsi: 80, maks: 150, cara: 'direbus atau ditumis sedikit minyak'),
  Pangan(kode: 'FR025', nama: 'Daging sapi (kurus)', kelompok: 'hewani', kkal: 174.0, protein: 19.6, lemak: 10.0, karbo: 0.0, porsi: 60, maks: 120, cara: 'direbus atau dipanggang'),
  Pangan(kode: 'CP077', nama: 'Tempe', kelompok: 'nabati', kkal: 201.0, protein: 20.8, lemak: 8.8, karbo: 13.5, porsi: 50, maks: 100, cara: 'dikukus atau dipanggang'),
  Pangan(kode: 'CP061', nama: 'Tahu', kelompok: 'nabati', kkal: 80.0, protein: 10.9, lemak: 4.7, karbo: 0.8, porsi: 100, maks: 200, cara: 'dikukus atau dipanggang'),
  Pangan(kode: 'CP008', nama: 'Kacang merah, rebus', kelompok: 'nabati', kkal: 158.0, protein: 10.3, lemak: 0.9, karbo: 28.2, porsi: 80, maks: 150, cara: 'direbus'),
  Pangan(kode: 'DP002', nama: 'Bayam, rebus', kelompok: 'sayur', kkal: 23.0, protein: 1.2, lemak: 0.6, karbo: 3.7, porsi: 100, maks: 200, cara: ''),
  Pangan(kode: 'DP014', nama: 'Kangkung, rebus', kelompok: 'sayur', kkal: 22.0, protein: 2.5, lemak: 0.6, karbo: 3.1, porsi: 100, maks: 200, cara: ''),
  Pangan(kode: 'DP020', nama: 'Wortel, rebus', kelompok: 'sayur', kkal: 28.0, protein: 0.7, lemak: 0.5, karbo: 6.3, porsi: 80, maks: 150, cara: ''),
  Pangan(kode: 'DP003', nama: 'Buncis, rebus', kelompok: 'sayur', kkal: 30.0, protein: 2.2, lemak: 0.2, karbo: 6.4, porsi: 100, maks: 200, cara: ''),
  Pangan(kode: 'DR123', nama: 'Labu siam', kelompok: 'sayur', kkal: 30.0, protein: 0.6, lemak: 0.1, karbo: 6.7, porsi: 100, maks: 200, cara: 'direbus atau ditumis sedikit minyak'),
  Pangan(kode: 'DR141', nama: 'Sawi', kelompok: 'sayur', kkal: 28.0, protein: 2.3, lemak: 0.3, karbo: 4.0, porsi: 100, maks: 200, cara: 'direbus atau ditumis sedikit minyak'),
  Pangan(kode: 'ER074', nama: 'Pisang ambon', kelompok: 'buah', kkal: 108.0, protein: 1.0, lemak: 0.8, karbo: 24.3, porsi: 100, maks: 200, cara: ''),
  Pangan(kode: 'ER073', nama: 'Pepaya', kelompok: 'buah', kkal: 46.0, protein: 0.5, lemak: 0.1, karbo: 12.2, porsi: 150, maks: 250, cara: ''),
  Pangan(kode: 'ER004', nama: 'Apel', kelompok: 'buah', kkal: 58.0, protein: 0.3, lemak: 0.4, karbo: 14.9, porsi: 120, maks: 250, cara: ''),
  Pangan(kode: 'ER039', nama: 'Jeruk manis', kelompok: 'buah', kkal: 45.0, protein: 0.9, lemak: 0.2, karbo: 11.2, porsi: 150, maks: 250, cara: ''),
  Pangan(kode: 'ER105', nama: 'Semangka', kelompok: 'buah', kkal: 28.0, protein: 0.5, lemak: 0.2, karbo: 6.9, porsi: 200, maks: 300, cara: ''),
  Pangan(kode: 'ER031', nama: 'Jambu biji', kelompok: 'buah', kkal: 64.0, protein: 0.9, lemak: 0.3, karbo: 12.2, porsi: 150, maks: 250, cara: ''),
  Pangan(kode: 'JR006', nama: 'Susu sapi segar', kelompok: 'susu', kkal: 61.0, protein: 3.2, lemak: 3.5, karbo: 4.3, porsi: 200, maks: 300, cara: ''),
  Pangan(kode: 'JP011', nama: 'Yoghurt', kelompok: 'susu', kkal: 52.0, protein: 3.3, lemak: 2.5, karbo: 4.0, porsi: 150, maks: 300, cara: ''),
  Pangan(kode: 'CP013', nama: 'Kacang tanah, rebus', kelompok: 'camilan', kkal: 220.0, protein: 10.6, lemak: 18.0, karbo: 8.0, porsi: 30, maks: 60, cara: ''),
];

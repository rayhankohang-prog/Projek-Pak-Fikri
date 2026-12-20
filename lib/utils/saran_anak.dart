// Saran umum berdasarkan status gizi anak. Sengaja tidak memuat target kalori,
// diet, atau bulking: untuk anak, pengaturan berat badan perlu pendampingan
// tenaga kesehatan.
class SaranAnak {
  final String judul;
  final String ringkas;
  final List<String> poin;
  // 0 = baik, 1 = perlu perhatian, 2 = sebaiknya segera konsultasi
  final int tingkat;

  const SaranAnak({
    required this.judul,
    required this.ringkas,
    required this.poin,
    required this.tingkat,
  });

  static const String catatanKaki =
      'Hasil ini penapisan awal berdasarkan IMT menurut umur (WHO Reference 2007 / Permenkes No. 2 Tahun 2020), bukan diagnosis. Penegakan diagnosis dan penanganan dilakukan oleh tenaga kesehatan.';

  static SaranAnak untuk(String kategori) {
    switch (kategori) {
      case 'Gizi baik':
        return const SaranAnak(
          judul: 'Pertumbuhan sesuai usia',
          ringkas: 'IMT anak berada dalam rentang normal untuk usia dan jenis kelaminnya.',
          tingkat: 0,
          poin: [
            'Berikan makanan beragam: sumber karbohidrat, protein (ikan, telur, daging, tahu, tempe), sayur, dan buah.',
            'Biasakan sarapan dan minum air putih, serta batasi minuman manis dan makanan olahan.',
            'Dorong aktivitas fisik setiap hari dan pastikan tidur cukup.',
            'Ukur berat dan tinggi secara berkala untuk memantau pertumbuhan.',
            'Bila ingin berat badan naik dengan sehat, fokus pada mutu makanan dan aktivitas. Tidak ada target kalori tambahan untuk anak.',
          ],
        );
      case 'Gizi kurang':
        return const SaranAnak(
          judul: 'IMT di bawah rentang normal',
          ringkas: 'IMT anak lebih rendah dari rentang normal untuk usianya. Sebaiknya diperiksakan ke tenaga kesehatan.',
          tingkat: 1,
          poin: [
            'Periksakan anak ke puskesmas atau dokter anak untuk memastikan penyebabnya.',
            'Jangan menambah porsi secara berlebihan atau memberi suplemen tanpa anjuran tenaga kesehatan.',
            'Saat konsultasi, sampaikan kebiasaan makan, nafsu makan, dan riwayat sakit anak.',
          ],
        );
      case 'Gizi buruk':
        return const SaranAnak(
          judul: 'IMT jauh di bawah rentang normal',
          ringkas: 'IMT anak sangat rendah untuk usianya. Sebaiknya segera diperiksakan ke tenaga kesehatan.',
          tingkat: 2,
          poin: [
            'Segera periksakan anak ke puskesmas, dokter anak, atau fasilitas kesehatan terdekat.',
            'Jangan menunggu atau mencoba mengatasinya sendiri dengan menambah porsi atau suplemen.',
            'Bawa catatan berat, tinggi, dan kebiasaan makan anak saat konsultasi.',
          ],
        );
      case 'Gizi lebih':
        return const SaranAnak(
          judul: 'IMT di atas rentang normal',
          ringkas: 'IMT anak lebih tinggi dari rentang normal untuk usianya. Konsultasikan ke layanan kesehatan terdekat.',
          tingkat: 1,
          poin: [
            'Konsultasikan ke klinik atau layanan kesehatan terdekat untuk panduan yang sesuai usia anak.',
            'Hindari diet ketat atau membatasi makan anak tanpa pendampingan tenaga kesehatan.',
            'Sementara itu, kurangi minuman manis serta makanan tinggi gula dan lemak, dan perbanyak aktivitas fisik yang menyenangkan.',
          ],
        );
      default:
        return const SaranAnak(
          judul: 'IMT jauh di atas rentang normal',
          ringkas: 'IMT anak sangat tinggi untuk usianya. Sebaiknya segera dikonsultasikan ke tenaga kesehatan.',
          tingkat: 2,
          poin: [
            'Konsultasikan ke klinik atau layanan kesehatan terdekat untuk pemeriksaan dan panduan yang sesuai usia anak.',
            'Hindari diet ketat atau membatasi makan anak tanpa pendampingan tenaga kesehatan.',
            'Sementara itu, kurangi minuman manis serta makanan tinggi gula dan lemak, dan perbanyak aktivitas fisik yang menyenangkan.',
          ],
        );
    }
  }
}

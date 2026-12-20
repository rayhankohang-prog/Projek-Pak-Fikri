// Satu makanan yang dicatat pada hari tertentu. Nilai gizi disimpan sebagai
// hasil hitung saat dicatat (berdasarkan TKPI per 100 g), jadi riwayat tetap
// sama walaupun data pangan berubah di versi aplikasi berikutnya.
class Asupan {
  final int? id;
  final int profilId;
  final String tanggal; // dd/MM/yyyy, sama dengan format Catatan
  final String waktu; // Sarapan | Makan siang | Makan malam | Camilan
  final String kode;
  final String nama;
  final double gram;
  final double kkal;
  final double protein;
  final double lemak;
  final double karbo;

  const Asupan({
    this.id,
    required this.profilId,
    required this.tanggal,
    required this.waktu,
    required this.kode,
    required this.nama,
    required this.gram,
    required this.kkal,
    required this.protein,
    required this.lemak,
    required this.karbo,
  });

  static const List<String> daftarWaktu = [
    'Sarapan',
    'Makan siang',
    'Makan malam',
    'Camilan',
  ];

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'profil_id': profilId,
      'tanggal': tanggal,
      'waktu': waktu,
      'kode': kode,
      'nama': nama,
      'gram': gram,
      'kkal': kkal,
      'protein': protein,
      'lemak': lemak,
      'karbo': karbo,
    };
  }

  factory Asupan.fromMap(Map<String, dynamic> m) {
    return Asupan(
      id: m['id'] as int?,
      profilId: m['profil_id'] as int,
      tanggal: m['tanggal'] as String,
      waktu: m['waktu'] as String,
      kode: m['kode'] as String,
      nama: m['nama'] as String,
      gram: (m['gram'] as num).toDouble(),
      kkal: (m['kkal'] as num).toDouble(),
      protein: (m['protein'] as num).toDouble(),
      lemak: (m['lemak'] as num).toDouble(),
      karbo: (m['karbo'] as num).toDouble(),
    );
  }
}

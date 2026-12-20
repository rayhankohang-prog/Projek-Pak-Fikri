class Catatan {
  final int? id;
  final int profilId;
  final String tanggal;
  final double berat;
  final double tinggi;
  final int usia;
  final String gender;
  final String aktivitas;
  final double bmi;
  final String kategori;
  final int bmr;
  final int kalori;
  // 'dewasa' atau 'anak'. Untuk anak: usiaBulan dan zscore terisi, bmr dan kalori = 0.
  final String jenis;
  final int? usiaBulan;
  final double? zscore;

  bool get anak => jenis == 'anak';

  const Catatan({
    this.id,
    required this.profilId,
    required this.tanggal,
    required this.berat,
    required this.tinggi,
    required this.usia,
    required this.gender,
    required this.aktivitas,
    required this.bmi,
    required this.kategori,
    required this.bmr,
    required this.kalori,
    this.jenis = 'dewasa',
    this.usiaBulan,
    this.zscore,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'profil_id': profilId,
      'tanggal': tanggal,
      'berat': berat,
      'tinggi': tinggi,
      'usia': usia,
      'gender': gender,
      'aktivitas': aktivitas,
      'bmi': bmi,
      'kategori': kategori,
      'bmr': bmr,
      'kalori': kalori,
      'jenis': jenis,
      'usia_bulan': usiaBulan,
      'zscore': zscore,
    };
  }

  factory Catatan.fromMap(Map<String, dynamic> m) {
    return Catatan(
      id: m['id'] as int?,
      profilId: m['profil_id'] as int,
      tanggal: m['tanggal'] as String,
      berat: (m['berat'] as num).toDouble(),
      tinggi: (m['tinggi'] as num).toDouble(),
      usia: m['usia'] as int,
      gender: m['gender'] as String,
      aktivitas: m['aktivitas'] as String,
      bmi: (m['bmi'] as num).toDouble(),
      kategori: m['kategori'] as String,
      bmr: m['bmr'] as int,
      kalori: m['kalori'] as int,
      jenis: (m['jenis'] as String?) ?? 'dewasa',
      usiaBulan: m['usia_bulan'] as int?,
      zscore: m['zscore'] == null ? null : (m['zscore'] as num).toDouble(),
    );
  }
}

import '../utils/gizi_anak.dart';

class Profil {
  final int? id;
  final String nama;
  final String gender;
  final int usia;
  final double tinggi;
  final String aktivitas;
  final String program; // Pertahankan | Diet | Bulking
  final String intensitas; // Ringan | Sedang
  final double? targetBerat;
  final DateTime? tanggalLahir;
  final int? durasiMinggu; // durasi program yang dipilih
  final DateTime? mulaiProgram; // null = belum dimulai

  const Profil({
    this.id,
    required this.nama,
    required this.gender,
    required this.usia,
    required this.tinggi,
    required this.aktivitas,
    this.program = 'Pertahankan',
    this.intensitas = 'Ringan',
    this.targetBerat,
    this.tanggalLahir,
    this.durasiMinggu,
    this.mulaiProgram,
  });

  // Usia dalam bulan pada tanggal tertentu. Profil lama tanpa tanggal lahir
  // memakai usia tahun yang tersimpan.
  int usiaBulanPada(DateTime pada) {
    final lahir = tanggalLahir;
    if (lahir == null) return usia * 12;
    return GiziAnak.hitungUsiaBulan(lahir, pada);
  }

  int usiaTahunPada(DateTime pada) => usiaBulanPada(pada) ~/ 12;

  // true = mode anak (di bawah 18 tahun)
  bool get anak => usiaBulanPada(DateTime.now()) < GiziAnak.batasDewasaBulan;

  String get labelUsia {
    final b = usiaBulanPada(DateTime.now());
    return anak ? GiziAnak.labelUsia(b) : '${b ~/ 12} th';
  }

  Profil copyWith({
    String? nama,
    String? gender,
    int? usia,
    double? tinggi,
    String? aktivitas,
    String? program,
    String? intensitas,
    double? targetBerat,
    bool hapusTarget = false,
    DateTime? tanggalLahir,
    int? durasiMinggu,
    DateTime? mulaiProgram,
    bool hapusMulai = false,
  }) {
    return Profil(
      id: id,
      nama: nama ?? this.nama,
      gender: gender ?? this.gender,
      usia: usia ?? this.usia,
      tinggi: tinggi ?? this.tinggi,
      aktivitas: aktivitas ?? this.aktivitas,
      program: program ?? this.program,
      intensitas: intensitas ?? this.intensitas,
      targetBerat: hapusTarget ? null : (targetBerat ?? this.targetBerat),
      tanggalLahir: tanggalLahir ?? this.tanggalLahir,
      durasiMinggu: durasiMinggu ?? this.durasiMinggu,
      mulaiProgram: hapusMulai ? null : (mulaiProgram ?? this.mulaiProgram),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'gender': gender,
      'usia': usia,
      'tinggi': tinggi,
      'aktivitas': aktivitas,
      'program': program,
      'intensitas': intensitas,
      'target_berat': targetBerat,
      'tanggal_lahir': tanggalLahir?.toIso8601String(),
      'durasi_minggu': durasiMinggu,
      'mulai_program': mulaiProgram?.toIso8601String(),
    };
  }

  factory Profil.fromMap(Map<String, dynamic> m) {
    return Profil(
      id: m['id'] as int?,
      nama: m['nama'] as String,
      gender: m['gender'] as String,
      usia: m['usia'] as int,
      tinggi: (m['tinggi'] as num).toDouble(),
      aktivitas: m['aktivitas'] as String,
      program: m['program'] as String,
      intensitas: m['intensitas'] as String,
      targetBerat: m['target_berat'] == null
          ? null
          : (m['target_berat'] as num).toDouble(),
      tanggalLahir: m['tanggal_lahir'] == null
          ? null
          : DateTime.tryParse(m['tanggal_lahir'] as String),
      durasiMinggu: m['durasi_minggu'] as int?,
      mulaiProgram: m['mulai_program'] == null
          ? null
          : DateTime.tryParse(m['mulai_program'] as String),
    );
  }
}

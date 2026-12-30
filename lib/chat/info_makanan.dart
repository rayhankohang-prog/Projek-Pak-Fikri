// Menjawab pertanyaan "berapa kalori <makanan>?" dari data TKPI.
// Dipakai di mesin_chat.dart (fungsi jawab).
import '../data/makanan_jadi.dart';
import '../data/tkpi_pangan.dart';

// Kata yang terlalu umum untuk menunjuk satu makanan
const _kataUmum = {
  'kuning', 'muda', 'segar', 'manis', 'putih', 'merah', 'mas', 'sapi',
  'ayam', 'biji', 'siam', 'beras', 'jalar', 'ambon', 'tanah',
};

bool _ada(String teks, String kata) => RegExp('\\b$kata(nya)?\\b').hasMatch(teks);

// Nama tanpa keterangan: "Bayam, rebus" menjadi "bayam"
String _namaPokok(Pangan p) =>
    p.nama.toLowerCase().split(RegExp(r'[,(]')).first.trim();

List<Pangan> cariPangan(String t) {
  // Nama lengkap didahulukan, baru satu kata (misal "nasi" atau "ikan")
  final persis = daftarPangan.where((p) => _ada(t, _namaPokok(p))).toList();
  if (persis.isNotEmpty) return persis;
  return daftarPangan
      .where((p) => _namaPokok(p)
          .split(' ')
          .any((k) => !_kataUmum.contains(k) && _ada(t, k)))
      .toList();
}

String _angka(double v) => v.toStringAsFixed(1).replaceAll('.', ',');

// Cari makanan jadi. Alias terpanjang diperiksa dulu, lalu dihapus dari teks,
// supaya "nasi goreng" tidak ikut terbaca sebagai "nasi putih".
({List<MakananJadi> hasil, String sisa}) cariMakananJadi(String t) {
  final semua = [
    for (final m in daftarMakananJadi)
      for (final a in m.alias) (alias: a, makanan: m),
  ]..sort((a, b) => b.alias.length.compareTo(a.alias.length));
  final hasil = <MakananJadi>[];
  var sisa = t;
  for (final e in semua) {
    final pola = RegExp('\\b${e.alias}(nya)?\\b');
    if (!pola.hasMatch(sisa)) continue;
    if (!hasil.contains(e.makanan)) hasil.add(e.makanan);
    sisa = sisa.replaceAll(pola, ' ');
  }
  return (hasil: hasil, sisa: sisa);
}

String _barisJadi(MakananJadi m, int? gram, int? jumlah) {
  final catatan = m.catatan.isEmpty ? '' : '\n  ${m.catatan}';
  if (m.resmi) {
    final g = gram ?? 100;
    return '• ${m.nama} ($g g): ${(m.kkal100! * g / 100).round()} kkal, '
        'protein ${_angka(m.protein100! * g / 100)} g, '
        'lemak ${_angka(m.lemak100! * g / 100)} g, '
        'karbo ${_angka(m.karbo100! * g / 100)} g$catatan';
  }
  // Jumlah hanya dikalikan untuk makanan yang punya satuan
  final n = m.satuan == null ? 1 : (jumlah ?? 1);
  final min = m.kkalMin! * n;
  final maks = m.kkalMaks! * n;
  final kkal = min == maks ? '$min' : '$min-$maks';
  final porsi = n > 1 ? '$n ${m.satuan}' : m.porsi!;
  return '• ${m.nama} ($porsi): sekitar $kkal kkal$catatan\n  Perkiraan, sumber: ${m.sumber}.';
}

// null = bukan pertanyaan gizi makanan, biar diproses aturan lain
String? jawabInfoMakanan(String t, {required bool anak}) {
  final jadi = cariMakananJadi(t);
  final tanyaGizi = RegExp(r'kalori|kkal|gizi|protein|lemak|karbo').hasMatch(t);
  // "dimsum berapa bos" juga dianggap bertanya kalori
  final tanyaBerapa = jadi.hasil.isNotEmpty && RegExp(r'\b(berapa|brp)\b').hasMatch(t);
  if (!tanyaGizi && !tanyaBerapa) return null;

  final hasil = cariPangan(jadi.sisa);
  final ada = hasil.isNotEmpty || jadi.hasil.isNotEmpty;
  final tanyaDiri = RegExp(r'\b(saya|aku|target|kebutuhan|harian)\b').hasMatch(t);
  final tanyaKalori = t.contains('kalori') || t.contains('kkal');

  if (!ada && (!tanyaKalori || tanyaDiri)) return null;

  // Mode anak tidak menampilkan angka kalori
  if (anak) {
    return 'Untuk anak, aku tidak menghitung kalori. Utamakan makanan beragam dan gizi seimbang.';
  }
  // Bahan yang digoreng beda nilainya dengan data bahan mentah di TKPI
  if (!ada || (jadi.hasil.isEmpty && jadi.sisa.contains('goreng'))) {
    return 'Data untuk makanan itu belum ada. Coba tanyakan makanan lain, misalnya "kalori ayam geprek", "kalori dimsum", atau "kalori nasi putih". Yang belum ada bisa dicatat manual di menu Makan.';
  }

  // Berat atau jumlah bisa disebut di pertanyaan, contoh "150 gram" atau "5 dimsum"
  final cocok = RegExp(r'(\d+)\s*(gram|gr|g)\b').firstMatch(t);
  final gram = int.tryParse(cocok?.group(1) ?? '');
  final banyak = cocok == null ? RegExp(r'\b(\d{1,2})\b').firstMatch(t) : null;
  final jumlah = int.tryParse(banyak?.group(1) ?? '');

  final baris = [
    for (final m in jadi.hasil) _barisJadi(m, gram, jumlah),
    for (final p in hasil)
      '• ${p.nama} (${gram ?? 100} g): ${p.kkalUntuk(gram ?? 100).round()} kkal, '
          'protein ${_angka(p.protein * (gram ?? 100) / 100)} g, '
          'lemak ${_angka(p.lemak * (gram ?? 100) / 100)} g, '
          'karbo ${_angka(p.karbo * (gram ?? 100) / 100)} g',
  ];
  final tkpi = hasil.isNotEmpty || jadi.hasil.any((m) => m.resmi);
  return '${baris.join('\n')}${tkpi ? '\n\nSumber data per gram: TKPI Kemenkes.' : ''}';
}

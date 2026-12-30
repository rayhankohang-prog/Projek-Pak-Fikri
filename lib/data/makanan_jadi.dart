// Makanan jadi (siap santap) untuk asisten gizi. Dart murni.
// Dipakai di chat/info_makanan.dart. Tidak dipakai penyusun menu.

class MakananJadi {
  final String nama;
  // Kata yang dikenali di pertanyaan (huruf kecil)
  final List<String> alias;
  final String catatan;

  // Data resmi TKPI, nilai per 100 gram. Null bila hanya perkiraan.
  final double? kkal100;
  final double? protein100;
  final double? lemak100;
  final double? karbo100;

  // Perkiraan kalori per porsi (rentang bawah dan atas), bukan data TKPI
  final int? kkalMin;
  final int? kkalMaks;
  final String? porsi;
  final String? sumber;
  // Nama satuan bila bisa dihitung, contoh "5 buah dimsum"
  final String? satuan;

  const MakananJadi.tkpi(this.nama, this.alias,
      {required double kkal,
      required double protein,
      required double lemak,
      required double karbo,
      this.catatan = ''})
      : kkal100 = kkal,
        protein100 = protein,
        lemak100 = lemak,
        karbo100 = karbo,
        kkalMin = null,
        kkalMaks = null,
        porsi = null,
        sumber = null,
        satuan = null;

  const MakananJadi.perkiraan(this.nama, this.alias,
      {required int min,
      required int maks,
      required String this.porsi,
      required String this.sumber,
      this.satuan,
      this.catatan = ''})
      : kkalMin = min,
        kkalMaks = maks,
        kkal100 = null,
        protein100 = null,
        lemak100 = null,
        karbo100 = null;

  bool get resmi => kkal100 != null;
}

const List<MakananJadi> daftarMakananJadi = [
  // ---------------- Perkiraan per porsi (tidak ada di TKPI)
  MakananJadi.perkiraan('Ayam geprek', ['ayam geprek', 'geprek'],
      min: 300, maks: 400, porsi: '1 potong, tanpa nasi', sumber: 'IDN Times, Hello Sehat',
      catatan: 'Dengan nasi putih sekitar 600-700 kkal.'),
  MakananJadi.perkiraan('Dimsum ayam/udang', ['dimsum ayam', 'dimsum udang', 'dimsum', 'dim sum'],
      min: 50, maks: 50, porsi: '1 buah', satuan: 'buah', sumber: 'Hello Sehat',
      catatan: 'Ukuran besar atau digoreng bisa jauh lebih tinggi.'),
  MakananJadi.perkiraan('Siomay', ['siomay', 'siomai', 'somay'],
      min: 51, maks: 51, porsi: '1 buah', satuan: 'buah', sumber: 'Halodoc',
      catatan: 'Satu porsi dengan bumbu kacang bisa sampai 500 kkal.'),
  MakananJadi.perkiraan('Batagor', ['batagor'],
      min: 58, maks: 58, porsi: '1 buah', satuan: 'buah', sumber: 'Halodoc',
      catatan: 'Belum termasuk bumbu kacang.'),
  MakananJadi.perkiraan('Nasi goreng', ['nasi goreng', 'nasgor'],
      min: 300, maks: 700, porsi: '1 porsi', sumber: 'IDN Times',
      catatan: 'Polos 300-400, dengan ayam 500-600, spesial 600-700.'),
  MakananJadi.perkiraan('Mie goreng instan', ['mie goreng instan', 'indomie goreng', 'mi goreng instan'],
      min: 380, maks: 400, porsi: '1 bungkus', sumber: 'Halodoc'),
  MakananJadi.perkiraan('Mie goreng', ['mie goreng', 'mi goreng'],
      min: 500, maks: 650, porsi: '1 porsi gerobakan', sumber: 'Halodoc'),
  MakananJadi.perkiraan('Bakso', ['bakso', 'baso'],
      min: 250, maks: 600, porsi: '1 mangkuk', sumber: 'IDN Times',
      catatan: 'Bakso saja 250-350, dengan mie atau bihun 400-600.'),
  MakananJadi.perkiraan('Mie ayam', ['mie ayam', 'mi ayam'],
      min: 400, maks: 500, porsi: '1 porsi', sumber: 'IDN Times, Hello Sehat',
      catatan: 'Ditambah bakso menjadi sekitar 500-650 kkal.'),
  MakananJadi.perkiraan('Seblak', ['seblak'],
      min: 350, maks: 500, porsi: '1 porsi dengan kerupuk, telur, sosis', sumber: 'Alodokter'),
  MakananJadi.perkiraan('Martabak manis', ['martabak manis', 'terang bulan'],
      min: 270, maks: 270, porsi: '1 potong', satuan: 'potong', sumber: 'Hello Sehat'),
  MakananJadi.perkiraan('Martabak telur', ['martabak telur', 'martabak telor'],
      min: 250, maks: 350, porsi: 'ukuran sedang, 100 gram', sumber: 'Alodokter',
      catatan: 'Satu loyang besar bisa 1.000-1.500 kkal.'),
  MakananJadi.perkiraan('Nasi Padang', ['nasi padang'],
      min: 600, maks: 1000, porsi: '1 bungkus', sumber: 'IDN Times, Halodoc',
      catatan: 'Sangat tergantung lauk dan kuahnya.'),
  MakananJadi.perkiraan('Gorengan', ['gorengan'],
      min: 55, maks: 150, porsi: '1 buah', satuan: 'buah', sumber: 'Hello Sehat'),
  MakananJadi.perkiraan('Es teh manis', ['es teh manis', 'teh manis', 'es teh'],
      min: 120, maks: 150, porsi: '1 gelas 250 ml', satuan: 'gelas', sumber: 'Alodokter'),
  MakananJadi.perkiraan('Es kopi susu gula aren', ['es kopi susu', 'kopi susu', 'kopi gula aren'],
      min: 180, maks: 180, porsi: '1 gelas', satuan: 'gelas', sumber: 'Hipwee'),
  MakananJadi.perkiraan('Boba milk tea', ['boba'],
      min: 455, maks: 455, porsi: '1 gelas 700 ml', satuan: 'gelas', sumber: 'Hipwee'),

  // ---------------- Data resmi TKPI (per 100 gram)
  MakananJadi.tkpi('Ayam goreng (dada, Sukabumi)', ['ayam goreng'],
      kkal: 244, protein: 36.7, lemak: 9.2, karbo: 1.0,
      catatan: 'Ayam goreng tepung atau cepat saji bisa lebih tinggi.'),
  MakananJadi.tkpi('Rendang sapi', ['rendang'],
      kkal: 193, protein: 22.6, lemak: 7.9, karbo: 7.8),
  MakananJadi.tkpi('Rawon', ['rawon'], kkal: 60, protein: 5.4, lemak: 2.5, karbo: 4.0),
  MakananJadi.tkpi('Soto Betawi', ['soto betawi'],
      kkal: 135, protein: 2.5, lemak: 8.8, karbo: 11.5),
  MakananJadi.tkpi('Soto Kudus', ['soto kudus', 'soto'],
      kkal: 38, protein: 2.6, lemak: 2.3, karbo: 1.8,
      catatan: 'Hanya sotonya, belum dengan nasi. Soto daerah lain berbeda.'),
  MakananJadi.tkpi('Soto Madura', ['soto madura'],
      kkal: 60, protein: 3.5, lemak: 4.5, karbo: 1.3),
  MakananJadi.tkpi('Gado-gado', ['gado gado', 'gado-gado'],
      kkal: 137, protein: 6.1, lemak: 3.2, karbo: 21.0),
  MakananJadi.tkpi('Ketoprak', ['ketoprak'],
      kkal: 153, protein: 7.9, lemak: 7.7, karbo: 13.0),
  MakananJadi.tkpi('Gudeg', ['gudeg'], kkal: 160, protein: 3.3, lemak: 9.2, karbo: 16.0),
  MakananJadi.tkpi('Rujak cingur', ['rujak cingur'],
      kkal: 153, protein: 11.3, lemak: 8.4, karbo: 8.0),
  MakananJadi.tkpi('Pempek kapal selam', ['pempek', 'empek empek'],
      kkal: 152, protein: 4.5, lemak: 2.3, karbo: 28.2),
  MakananJadi.tkpi('Tahu goreng', ['tahu goreng'],
      kkal: 115, protein: 9.7, lemak: 8.5, karbo: 2.5),
  MakananJadi.tkpi('Tempe goreng', ['tempe goreng'],
      kkal: 350, protein: 24.5, lemak: 26.6, karbo: 10.4),
  MakananJadi.tkpi('Bakwan', ['bakwan'], kkal: 280, protein: 8.2, lemak: 10.2, karbo: 39.0),
  MakananJadi.tkpi('Nasi gurih (sejenis nasi uduk)', ['nasi uduk', 'nasi gurih'],
      kkal: 190, protein: 4.7, lemak: 7.5, karbo: 26.0),
];

import 'dart:math' as math;
import '../data/tkpi_pangan.dart';
import '../utils/helper.dart';

class ItemMenu {
  final Pangan pangan;
  final int gram;
  const ItemMenu(this.pangan, this.gram);
  double get kkal => pangan.kkalUntuk(gram);
}

class SesiMakan {
  final String nama;
  final List<ItemMenu> item;
  const SesiMakan(this.nama, this.item);
  double get kkal => item.fold(0.0, (a, b) => a + b.kkal);
}

class MenuHarian {
  final List<SesiMakan> sesi;
  const MenuHarian(this.sesi);
  double get kkal => sesi.fold(0.0, (a, b) => a + b.kkal);
}

// Menyusun contoh menu sehari mengikuti pola Isi Piringku (makanan pokok, lauk,
// sayur, buah). Porsi makanan pokok disesuaikan supaya total mendekati target kalori.
class SusunMenu {
  static const _pokokSarapan = ['AP001', 'AP005', 'BP011', 'AP024', 'AP010'];
  static const _pokokSiang = ['AP001', 'AP005', 'BR013', 'AP010', 'BP011'];
  static const _pokokMalam = ['AP001', 'AP005', 'BP011', 'BP008', 'AP010'];
  static const _laukSarapan = ['HR002', 'CP077', 'CP061'];
  static const _hewani = ['GR007', 'GR053', 'GR030', 'GR046', 'GR084', 'FR025'];
  static const _nabati = ['CP077', 'CP061', 'CP008'];
  static const _sayur = ['DP002', 'DP014', 'DP020', 'DP003', 'DR123', 'DR141'];
  static const _buah = ['ER074', 'ER073', 'ER004', 'ER039', 'ER105', 'ER031'];
  static const _ekstraSelingan = ['JP011', 'JR006', 'CP013', 'BP011'];

  static Pangan _ambil(String kode) =>
      daftarPangan.firstWhere((p) => p.kode == kode);

  static String _pilih(List<String> l, math.Random r) => l[r.nextInt(l.length)];

  static ItemMenu _standar(String kode) {
    final p = _ambil(kode);
    return ItemMenu(p, p.porsi);
  }

  static int _gramUntuk(Pangan p, double anggaranKkal) {
    final g = anggaranKkal / (p.kkal / 100);
    var b = (g / 10).round() * 10;
    if (b < 10) b = 10;
    if (b > p.maks) b = p.maks;
    return b;
  }

  static double _jumlah(List<ItemMenu> l) => l.fold(0.0, (a, b) => a + b.kkal);

  static SesiMakan _makanUtama(
    String nama,
    double anggaran,
    List<String> kodePokok,
    List<ItemMenu> tetap,
    math.Random r,
  ) {
    final sisa = anggaran - _jumlah(tetap);
    var pokok = _ambil(_pilih(kodePokok, r));
    var gram = _gramUntuk(pokok, sisa);
    // Bila batas porsinya tidak cukup (misalnya roti), pakai nasi
    if (gram == pokok.maks && pokok.kode != 'AP001' && sisa > pokok.kkalUntuk(pokok.maks) * 1.1) {
      pokok = _ambil('AP001');
      gram = _gramUntuk(pokok, sisa);
    }
    return SesiMakan(nama, [ItemMenu(pokok, gram), ...tetap]);
  }

  static SesiMakan _selingan(String nama, double anggaran, math.Random r) {
    final buah = _standar(_pilih(_buah, r));
    final ekstra = _ambil(_pilih(_ekstraSelingan, r));
    final gram = _gramUntuk(ekstra, anggaran - buah.kkal);
    return SesiMakan(nama, [buah, ItemMenu(ekstra, gram)]);
  }

  static MenuHarian harian(double targetKkal, math.Random r) {
    final sarapan = _makanUtama(
      'Sarapan',
      targetKkal * 0.25,
      _pokokSarapan,
      [_standar(_pilih(_laukSarapan, r)), _standar(_pilih(_sayur, r))],
      r,
    );
    final siang = _makanUtama(
      'Makan siang',
      targetKkal * 0.30,
      _pokokSiang,
      [
        _standar(_pilih(_hewani, r)),
        _standar(_pilih(_nabati, r)),
        _standar(_pilih(_sayur, r)),
        _standar(_pilih(_buah, r)),
      ],
      r,
    );
    final malam = _makanUtama(
      'Makan malam',
      targetKkal * 0.25,
      _pokokMalam,
      [
        _standar(_pilih([..._hewani, ..._nabati], r)),
        _standar(_pilih(_sayur, r)),
      ],
      r,
    );
    return MenuHarian([
      sarapan,
      _selingan('Selingan pagi', targetKkal * 0.10, r),
      siang,
      _selingan('Selingan sore', targetKkal * 0.10, r),
      malam,
    ]);
  }

  static String _barisItem(ItemMenu i) {
    final cara = i.pangan.cara.isEmpty ? '' : ', ${i.pangan.cara}';
    return '• ${i.pangan.nama} ${i.gram} g$cara (${fmtInt(i.kkal.round())} kkal)';
  }

  static String teks(MenuHarian m, double target) {
    final b = StringBuffer();
    b.writeln('Total sekitar ${fmtInt(m.kkal.round())} kkal (target ${fmtInt(target.round())} kkal).');
    for (final s in m.sesi) {
      b.writeln();
      b.writeln('${s.nama} (sekitar ${fmtInt(s.kkal.round())} kkal)');
      for (final i in s.item) {
        b.writeln(_barisItem(i));
      }
    }
    b.writeln();
    b.write('Nilai kalori dihitung dari TKPI Kemenkes dan berupa perkiraan. Olah dengan sedikit minyak, gula, dan garam.');
    return b.toString();
  }

  // Contoh menu anak: hanya nama makanan, tanpa gram dan tanpa kalori
  static String teksAnak(math.Random r) {
    String nama(String kode) => _ambil(kode).nama.toLowerCase();
    final b = StringBuffer();
    b.writeln('Contoh menu sehari untuk anak (porsi disesuaikan usia dan nafsu makan anak):');
    b.writeln();
    b.writeln('Sarapan');
    b.writeln('• ${_ambil(_pilih(_pokokSarapan, r)).nama}');
    b.writeln('• ${_ambil(_pilih(_laukSarapan, r)).nama}');
    b.writeln('• ${_ambil(_pilih(_buah, r)).nama}');
    b.writeln();
    b.writeln('Makan siang');
    b.writeln('• ${_ambil(_pilih(_pokokSiang, r)).nama}');
    b.writeln('• ${_ambil(_pilih(_hewani, r)).nama}');
    b.writeln('• ${_ambil(_pilih(_nabati, r)).nama}');
    b.writeln('• ${_ambil(_pilih(_sayur, r)).nama}');
    b.writeln();
    b.writeln('Selingan');
    b.writeln('• ${nama(_pilih(_buah, r))} atau ${nama(_pilih(['JP011', 'JR006'], r))}');
    b.writeln();
    b.writeln('Makan malam');
    b.writeln('• ${_ambil(_pilih(_pokokMalam, r)).nama}');
    b.writeln('• ${_ambil(_pilih([..._hewani, ..._nabati], r)).nama}');
    b.writeln('• ${_ambil(_pilih(_sayur, r)).nama}');
    b.writeln();
    b.write('Susun tiap kali makan mengikuti Isi Piringku: separuh piring sayur dan buah, separuhnya makanan pokok dan lauk.');
    return b.toString();
  }
}

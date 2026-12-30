// Menebak maksud pesan dengan model TF-IDF + Logistic Regression.
// Model dilatih di ml/latih_chatbot.py. Dipakai di mesin_chat.dart.
import 'dart:convert';
import 'dart:math' as math;
import 'model_data.dart';

final Map<String, dynamic> _model = jsonDecode(dataModel) as Map<String, dynamic>;

// Harus sama dengan normalisasi() di ml/latih_chatbot.py
String _normalisasi(String teks) {
  final kamus = _model['kamus'] as Map<String, dynamic>;
  return teks
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
      .split(RegExp(r'\s+'))
      .where((k) => k.isNotEmpty)
      .map((k) => kamus[k] ?? k)
      .join(' ');
}

// Memecah teks jadi n-gram kata atau huruf (sama seperti scikit-learn)
List<String> _potong(String teks, bool huruf, int awal, int akhir) {
  final kata = teks.split(' ').where((k) => k.isNotEmpty).toList();
  final hasil = <String>[];
  if (!huruf) {
    for (var n = awal; n <= akhir; n++) {
      for (var i = 0; i + n <= kata.length; i++) {
        hasil.add(kata.sublist(i, i + n).join(' '));
      }
    }
    return hasil;
  }
  for (final k in kata) {
    final w = ' $k ';
    for (var n = awal; n <= akhir; n++) {
      hasil.add(w.substring(0, math.min(n, w.length)));
      for (var i = 1; i + n <= w.length; i++) {
        hasil.add(w.substring(i, i + n));
      }
      if (w.length <= n) break;
    }
  }
  return hasil;
}

// Mengembalikan maksud dan tingkat keyakinan (0 sampai 1)
({String maksud, double yakin}) tebakMaksud(String pesan) {
  final bersih = _normalisasi(pesan);
  final kelas = (_model['kelas'] as List).cast<String>();
  final bobot = _model['bobot'] as List;
  final skor = [for (final b in _model['bias'] as List) (b as num).toDouble()];
  var geser = 0;

  for (final blok in _model['blok'] as List) {
    final vocab = blok['vocab'] as Map<String, dynamic>;
    final idf = blok['idf'] as List;
    final ngram = blok['ngram'] as List;

    // Hitung kemunculan n-gram, lalu TF-IDF dan normalisasi panjang
    final jumlah = <int, int>{};
    for (final g in _potong(bersih, blok['huruf'] as bool, ngram[0] as int, ngram[1] as int)) {
      final i = vocab[g] as int?;
      if (i != null) jumlah[i] = (jumlah[i] ?? 0) + 1;
    }
    final vektor = {
      for (final e in jumlah.entries)
        e.key: (1 + math.log(e.value)) * (idf[e.key] as num),
    };
    var panjang = math.sqrt(vektor.values.fold<double>(0, (t, v) => t + v * v));
    if (panjang == 0) panjang = 1;
    for (final e in vektor.entries) {
      for (var k = 0; k < skor.length; k++) {
        skor[k] += e.value / panjang * (bobot[k][geser + e.key] as num);
      }
    }
    geser += idf.length;
  }

  // Softmax
  final maks = skor.reduce(math.max);
  final eksp = [for (final s in skor) math.exp(s - maks)];
  final total = eksp.reduce((a, b) => a + b);
  final i = eksp.indexOf(eksp.reduce(math.max));
  final yakin = eksp[i] / total;
  final ragu = bersih.isEmpty || yakin < (_model['ambang'] as num);
  return (maksud: ragu ? 'lainnya' : kelas[i], yakin: yakin);
}

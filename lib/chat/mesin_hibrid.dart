// Mesin chat hibrid: aturan dan data lokal dulu, pertanyaan bebas ke Gemini.
// Kunci API tidak ditulis di kode. Dibaca dari kunci.json (lihat main.dart).
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/helper.dart';
import 'info_makanan.dart';
import 'mesin_chat.dart';

const _kunci = String.fromEnvironment('GEMINI_API_KEY');
// Diisi saat build web di Vercel: permintaan lewat server, tanpa kunci di browser
const _proxy = String.fromEnvironment('GEMINI_PROXY');
const _model = String.fromEnvironment('GEMINI_MODEL', defaultValue: 'gemini-3.5-flash-lite');

class MesinHibrid implements MesinChat {
  // Diisi main.dart dari kunci.json saat aplikasi dibuka
  static String kunciBawaan = _kunci;
  final MesinAturan _aturan;
  final String kunci;
  final http.Client _klien;
  // Riwayat percakapan supaya pertanyaan lanjutan dipahami
  final List<Map<String, dynamic>> _riwayat = [];

  MesinHibrid({MesinAturan? aturan, String? kunci, http.Client? klien})
      : _aturan = aturan ?? MesinAturan(),
        kunci = kunci ?? kunciBawaan,
        _klien = klien ?? http.Client();

  @override
  PesanChat sambutan(KonteksChat k) => _aturan.sambutan(k);

  // Pertanyaan yang cukup dijawab data lokal: tombol cepat dan kalori makanan biasa
  bool _cukupLokal(String t, KonteksChat k) {
    if ([...MesinAturan.saranDewasa, 'Menu lain'].any((s) => s.toLowerCase() == t)) {
      return true;
    }
    if (RegExp(r'apakah|kenapa|mengapa|bagaimana|gimana|goreng|kukus|steam|rebus|lebih|beda|sama jika|boleh|\?.*\?')
        .hasMatch(t)) {
      return false;
    }
    final info = jawabInfoMakanan(t, anak: false);
    return info != null && !info.contains('belum ada');
  }

  @override
  Future<PesanChat> jawab(String masukan, KonteksChat k) async {
    final t = masukan.toLowerCase().trim();
    final lokal = await _aturan.jawab(masukan, k);

    // Mode anak dan pertanyaan medis tetap memakai aturan yang sudah dibatasi
    final pakaiLokal = t.isEmpty || (kunci.isEmpty && _proxy.isEmpty) || k.anak || MesinAturan.medis(t) || _cukupLokal(t, k);
    if (pakaiLokal) {
      _catat(masukan, lokal.teks);
      return lokal;
    }

    try {
      final teks = await _tanyaModel(masukan, k);
      _catat(masukan, teks);
      return PesanChat(teks, saran: lokal.saran);
    } catch (e) {
      return PesanChat(
        '${lokal.teks}\n\n(Jawaban dari data lokal. ${_sebab(e)})',
        saran: lokal.saran,
      );
    }
  }

  // Penjelasan singkat kenapa model AI gagal, supaya mudah diperbaiki
  String _sebab(Object e) {
    if (e is TimeoutException) return 'Model AI terlalu lama menjawab.';
    final kode = RegExp(r'HTTP (\d+)').firstMatch('$e')?.group(1);
    return switch (kode) {
      '400' || '401' || '403' => 'Kunci API ditolak (kode $kode). Cek isi kunci.json.',
      '404' => 'Model AI tidak ditemukan (kode 404).',
      '429' => 'Batas pemakaian gratis tercapai (kode 429). Coba lagi nanti.',
      null => 'Model AI tidak bisa dihubungi. Cek koneksi internet.',
      _ => 'Server AI sedang bermasalah (kode $kode).',
    };
  }

  void _catat(String tanya, String jawab) {
    _riwayat.add({'role': 'user', 'parts': [{'text': tanya}]});
    _riwayat.add({'role': 'model', 'parts': [{'text': jawab}]});
    while (_riwayat.length > 12) {
      _riwayat.removeRange(0, 2);
    }
  }

  String _instruksi(KonteksChat k) {
    final b = StringBuffer(
      'Kamu Asisten Gizi di aplikasi BMI. Jawab dalam bahasa Indonesia santai, singkat (maksimal 120 kata), tanpa format markdown. '
      'Utamakan topik gizi, makanan, dan olahraga. Pertanyaan umum lain boleh dijawab singkat. '
      'Angka kalori sebut sebagai perkiraan. Kalau tidak tahu, katakan tidak tahu. '
      'Kamu bukan tenaga kesehatan: jangan mendiagnosis atau menyarankan obat dan suplemen. '
      'Jangan menyarankan diet ekstrem, puasa panjang, atau makan di bawah BMR. '
      'Bila pengguna menunjukkan tanda gangguan makan atau ingin menyakiti diri, jangan beri angka atau target, '
      'tanggapi dengan peduli dan arahkan ke tenaga kesehatan atau orang terdekat.',
    );
    final c = k.terbaru;
    if (c != null && !c.anak) {
      b.write(' Data pengguna: BMI ${c.bmi.toStringAsFixed(1)} (${c.kategori}), BMR ${fmtInt(c.bmr)} kkal, '
          'kebutuhan harian ${fmtInt(c.kalori)} kkal, program ${k.profil.program}.');
    }
    return b.toString();
  }

  Future<String> _tanyaModel(String masukan, KonteksChat k) async {
    final res = await _klien
        .post(
          _proxy.isNotEmpty
              ? Uri.base.resolve(_proxy)
              : Uri.https('generativelanguage.googleapis.com', '/v1beta/models/$_model:generateContent'),
          headers: {
            if (_proxy.isEmpty) 'x-goog-api-key': kunci,
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'system_instruction': {'parts': [{'text': _instruksi(k)}]},
            'contents': [
              ..._riwayat,
              {'role': 'user', 'parts': [{'text': masukan}]},
            ],
          }),
        )
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
    final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final bagian = data['candidates'][0]['content']['parts'] as List;
    final teks = bagian.map((p) => p['text'] ?? '').join().replaceAll('**', '').trim();
    if (teks.isEmpty) throw Exception('jawaban kosong');
    return teks;
  }
}

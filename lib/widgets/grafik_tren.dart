import 'dart:math' as math;
import 'package:flutter/foundation.dart' show ValueListenable, listEquals;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/catatan.dart';
import '../theme/app_theme.dart';
import '../utils/helper.dart';
import 'animasi_grafik.dart';
import 'bento_card.dart';

// Grafik garis perkembangan berat badan atau BMI, digambar tanpa package tambahan.
// Tampilan & animasi disamakan dengan grafik Latihan 7.2:
// - garis bantu putus-putus + label sumbu Y, garis rata-rata kuning,
// - semua titik tumbuh bersamaan dari dasar (1200 ms, easeOutCubic),
// - ketuk titik: menebal, yang lain meredup, muncul lencana nilainya.
// Catatan diurutkan dari yang paling lama ke terbaru.
class GrafikTren extends StatefulWidget {
  // Urutan bebas; widget ini yang mengurutkan menurut tanggal
  final List<Catatan> catatan;
  const GrafikTren({super.key, required this.catatan});

  @override
  State<GrafikTren> createState() => _GrafikTrenState();
}

class _GrafikTrenState extends State<GrafikTren> with TickerProviderStateMixin {
  static const double _tinggiGrafik = 190;

  bool _berat = true;
  late final MasukGrafik _masuk; // progres isi 0 -> 1
  late final PilihGrafik _pilih; // transisi pilih / batal pilih
  bool _sudahMulai = false;
  Size _ukuran = Size.zero; // ukuran terakhir (untuk hit-test)
  List<double> _nilaiTampil = const <double>[]; // nilai terakhir (hit-test)

  @override
  void initState() {
    super.initState();
    _masuk = MasukGrafik(this);
    _pilih = PilihGrafik(this);
    PemicuGrafik.nilai.addListener(_putarUlang);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_sudahMulai) {
      _sudahMulai = true;
      _masuk.putar(context);
    }
  }

  @override
  void didUpdateWidget(covariant GrafikTren lama) {
    super.didUpdateWidget(lama);
    // Data berubah -> mulai lagi dari 0. Data sama persis -> tidak diulang
    // (aman dari rebuild induk).
    if (_tanda(lama.catatan) != _tanda(widget.catatan)) _putarUlang();
  }

  @override
  void dispose() {
    PemicuGrafik.nilai.removeListener(_putarUlang);
    _masuk.dispose();
    _pilih.dispose();
    super.dispose();
  }

  int _tanda(List<Catatan> l) {
    return Object.hashAll(
      l.map((c) => Object.hash(c.id, c.berat, c.bmi, c.tanggal)),
    );
  }

  void _putarUlang() {
    if (!mounted) return;
    _pilih.reset();
    _masuk.putar(context);
  }

  List<Catatan> get _urut {
    final l = List<Catatan>.from(widget.catatan);
    l.sort((a, b) {
      final da = parseTanggal(a.tanggal);
      final db = parseTanggal(b.tanggal);
      if (da != null && db != null) {
        final c = da.compareTo(db);
        if (c != 0) return c;
      }
      return (a.id ?? 0).compareTo(b.id ?? 0);
    });
    // Grafik cukup memuat 12 catatan terakhir agar tetap terbaca
    return l.length > 12 ? l.sublist(l.length - 12) : l;
  }

  // ---------- Interaksi ----------
  void _ketuk(Offset lokal) {
    if (!_masuk.selesai) return; // abaikan saat masih tumbuh
    final n = _nilaiTampil.length;
    if (n < 2 || _ukuran.isEmpty) return;
    final g = _Geo(_ukuran, _nilaiTampil);

    var i = -1;
    if (lokal.dx >= _Geo.kiri - 14 && lokal.dx <= _Geo.kiri + g.lebar + 14) {
      final slot = g.lebar / (n - 1);
      i = ((lokal.dx - _Geo.kiri) / slot).round().clamp(0, n - 1).toInt();
    }
    _pilih.pilih(i);
  }

  Widget _tombol(String teks, bool nilai) {
    final aktif = _berat == nilai;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (_berat == nilai) return;
          setState(() => _berat = nilai);
          _putarUlang(); // data grafik berganti -> isi ulang dari 0
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 7),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: aktif ? Palet.permukaan : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: aktif
                ? [
                    BoxShadow(
                      color: Colors.black.withAlpha(18),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Text(
            teks,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: aktif ? Palet.aksen : Palet.redup,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = _urut;
    if (data.length < 2) return const SizedBox.shrink();
    final nilai = data.map((c) => _berat ? c.berat : c.bmi).toList();
    final label = data.map((c) => tanggalSingkat(c.tanggal)).toList();
    final anak = data.last.anak;
    final satuan = _berat ? ' kg' : '';
    _nilaiTampil = nilai;

    final ringkas = 'Grafik perkembangan ${_berat ? 'berat badan' : (anak ? 'IMT' : 'BMI')}, '
        '${label.first} ${fmt1(nilai.first)}$satuan sampai '
        '${label.last} ${fmt1(nilai.last)}$satuan';

    return BentoCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Perkembangan',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                width: 150,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: Palet.segmen,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Row(
                  children: [
                    _tombol('Berat', true),
                    _tombol(anak ? 'IMT' : 'BMI', false),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: _tinggiGrafik,
            width: double.infinity,
            child: LayoutBuilder(
              builder: (context, batas) {
                _ukuran = Size(batas.maxWidth, _tinggiGrafik);
                return Semantics(
                  label: ringkas,
                  child: RepaintBoundary(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapUp: (d) => _ketuk(d.localPosition),
                      child: CustomPaint(
                        size: Size.infinite,
                        painter: _LukisGrafik(
                          nilai: nilai,
                          label: label,
                          satuan: satuan,
                          warna: Theme.of(context).colorScheme.primary,
                          masuk: _masuk.animasi,
                          pilihAnim: _pilih.kontrol,
                          pilihan: _pilih.pilihan,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------
// Sumbu Y yang "bulat": batas bawah/atas dan langkah dibulatkan supaya label
// seperti 60, 62, 64, 66 (bukan 61,37 / 63,12). Selalu 3 sampai 4 selang.
// ---------------------------------------------------------------------
class _Sumbu {
  final double bawah;
  final double langkah;
  final int jumlah; // jumlah selang
  const _Sumbu(this.bawah, this.langkah, this.jumlah);

  double get atas => bawah + langkah * jumlah;
  double get rentang => langkah * jumlah;

  factory _Sumbu.dari(List<double> nilai) {
    var lo = nilai.reduce((a, b) => a < b ? a : b);
    var hi = nilai.reduce((a, b) => a > b ? a : b);
    final selisih = hi - lo;
    if (selisih < 0.5) {
      // Semua nilai hampir sama: beri ruang agar garis tidak menempel di tepi
      final tengah = (hi + lo) / 2;
      lo = tengah - 0.75;
      hi = tengah + 0.75;
    } else {
      lo -= selisih * 0.12;
      hi += selisih * 0.12;
    }
    final mentah = (hi - lo) / 3;
    final pangkat =
        math.pow(10, (math.log(mentah) / math.ln10).floor()).toDouble();
    final f = mentah / pangkat;
    final faktor = f <= 1
        ? 1.0
        : (f <= 2 ? 2.0 : (f <= 2.5 ? 2.5 : (f <= 5 ? 5.0 : 10.0)));
    final langkah = faktor * pangkat;
    final bawah = (lo / langkah).floor() * langkah;
    var jumlah = ((hi - bawah) / langkah).ceil();
    if (jumlah < 3) jumlah = 3;
    return _Sumbu(bawah, langkah, jumlah);
  }

  String format(double v) {
    final desimal =
        langkah % 1 == 0 ? 0 : ((langkah * 10) % 1 == 0 ? 1 : 2);
    return v.toStringAsFixed(desimal).replaceAll('.', ',');
  }
}

// ---------------------------------------------------------------------
// Geometri grafik untuk ukuran tertentu; dipakai painter & hit-test agar
// keduanya selalu sepakat.
// ---------------------------------------------------------------------
class _Geo {
  static const double kiri = 38.0;
  static const double kanan = 12.0;
  static const double atas = 26.0;
  static const double bawah = 24.0;

  final double lebar;
  final double tinggi;
  final int n;
  final _Sumbu sumbu;

  _Geo(Size size, List<double> nilai)
      : lebar = size.width - kiri - kanan,
        tinggi = size.height - atas - bawah,
        n = nilai.length,
        sumbu = _Sumbu.dari(nilai);

  double get dasar => atas + tinggi; // posisi y batas bawah sumbu

  double x(int i) => kiri + lebar * i / (n - 1);

  double yDari(double v) => atas + tinggi * (1 - (v - sumbu.bawah) / sumbu.rentang);
}

class _LukisGrafik extends CustomPainter {
  final List<double> nilai;
  final List<String> label;
  final String satuan;
  final Color warna;
  final Animation<double> masuk;
  final Animation<double> pilihAnim;
  final ValueListenable<PilihanGrafik> pilihan;

  // `repaint:` membuat paint() dipanggil tiap tick animasi tanpa membangun
  // ulang widget (sama seperti grafik di Latihan 7.2).
  _LukisGrafik({
    required this.nilai,
    required this.label,
    required this.satuan,
    required this.warna,
    required this.masuk,
    required this.pilihAnim,
    required this.pilihan,
  }) : super(repaint: Listenable.merge([masuk, pilihAnim, pilihan]));

  @override
  void paint(Canvas canvas, Size size) {
    final g = _Geo(size, nilai);
    if (g.lebar <= 0 || g.tinggi <= 0 || g.n < 2) return;

    final p = masuk.value.clamp(0.0, 1.0).toDouble(); // progres isi
    final t = pilihAnim.value;
    final pil = pilihan.value;
    final adaPilihan =
        AnimasiGrafik.lerp(pil.lama >= 0 ? 1 : 0, pil.baru >= 0 ? 1 : 0, t);
    final n = g.n;
    final dasar = g.dasar;

    // Semua titik tumbuh BERSAMAAN dari dasar ke posisi targetnya.
    double yAnim(double y) => dasar - (dasar - y) * p;
    final titik = <Offset>[
      for (var i = 0; i < n; i++) Offset(g.x(i), yAnim(g.yDari(nilai[i]))),
    ];

    // ---------- Garis bantu putus-putus + label sumbu Y ----------
    final cat = Paint()
      ..color = LukisBantu.garisBantu
      ..strokeWidth = 1;
    for (var i = 0; i <= g.sumbu.jumlah; i++) {
      final v = g.sumbu.bawah + g.sumbu.langkah * i;
      final y = g.yDari(v);
      LukisBantu.garisPutusDatar(canvas, _Geo.kiri, size.width, y, cat);
      final tp = LukisBantu.teks(g.sumbu.format(v), 11, Palet.redup);
      tp.paint(canvas, Offset(_Geo.kiri - tp.width - 8, y - tp.height / 2));
      tp.dispose();
    }

    // ---------- Isi di bawah garis ----------
    final isi = Path()..moveTo(titik.first.dx, dasar);
    for (final o in titik) {
      isi.lineTo(o.dx, o.dy);
    }
    isi.lineTo(titik.last.dx, dasar);
    isi.close();
    canvas.drawPath(
      isi,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [warna.withAlpha(60), warna.withAlpha(0)],
        ).createShader(Rect.fromLTWH(_Geo.kiri, _Geo.atas, g.lebar, g.tinggi)),
    );

    // ---------- Garis rata-rata kuning (ikut naik bersama titik) ----------
    final rata = nilai.reduce((a, b) => a + b) / n;
    final yRata = yAnim(g.yDari(rata));
    canvas.drawLine(
      Offset(_Geo.kiri, yRata),
      Offset(size.width, yRata),
      Paint()
        ..color = AnimasiGrafik.kuning
        ..strokeWidth = 1.5,
    );

    // ---------- Garis utama ----------
    final jalur = Path()..moveTo(titik.first.dx, titik.first.dy);
    for (var i = 1; i < n; i++) {
      jalur.lineTo(titik[i].dx, titik[i].dy);
    }
    canvas.drawPath(
      jalur,
      Paint()
        ..color = warna
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // ---------- Garis tegak penanda titik terpilih ----------
    for (var i = 0; i < n; i++) {
      final fokus = AnimasiGrafik.lerp(
          i == pil.lama ? 1 : 0, i == pil.baru ? 1 : 0, t);
      if (fokus <= 0) continue;
      LukisBantu.garisPutusTegak(
        canvas,
        titik[i].dx,
        titik[i].dy + 8,
        dasar,
        Paint()
          ..color = warna.withValues(alpha: 0.5 * fokus)
          ..strokeWidth = 1.2,
      );
    }

    // ---------- Titik data ----------
    // Titik terpilih menebal 19% (sama dengan donut), lainnya meredup.
    final munculTitik = (p / 0.2).clamp(0.0, 1.0).toDouble();
    for (var i = 0; i < n; i++) {
      final terakhir = i == n - 1;
      final fokus = AnimasiGrafik.lerp(
          i == pil.lama ? 1 : 0, i == pil.baru ? 1 : 0, t);
      final skala = 1 + AnimasiGrafik.tebalPilih * fokus;
      final alpha = munculTitik *
          (1 - AnimasiGrafik.redupPilih * adaPilihan * (1 - fokus));
      canvas.drawCircle(
        titik[i],
        (terakhir ? 6 : 4) * skala,
        Paint()..color = Palet.permukaan.withValues(alpha: alpha),
      );
      canvas.drawCircle(
        titik[i],
        (terakhir ? 4.2 : 2.8) * skala,
        Paint()..color = warna.withValues(alpha: alpha),
      );
    }

    // ---------- Label yang fade-in + count-up (setelah 25% progres) ----------
    final k = AnimasiGrafik.kLencana(p);
    if (k > 0) {
      // Nilai terakhir: angka naik 0 -> target, sinkron dengan garis.
      final tp = LukisBantu.teks(
        '${fmt1(nilai.last * p)}$satuan',
        11,
        warna.withValues(alpha: k),
        berat: FontWeight.w800,
      );
      tp.paint(canvas, Offset(titik.last.dx - tp.width, titik.last.dy - 22));
      tp.dispose();
    }

    // Label kuning rata-rata: fade-in + membesar, angka count-up.
    LukisBantu.labelKuning(
      canvas,
      'Rata-rata ${fmt1(rata * p)}$satuan',
      'Rata-rata ${fmt1(rata)}$satuan',
      _Geo.kiri - 28,
      yRata,
      k,
    );

    // ---------- Tanggal: awal, tengah, dan akhir saja ----------
    final indeks = <int>{0, n ~/ 2, n - 1}.toList()..sort();
    for (final i in indeks) {
      final awal = i == 0;
      final akhir = i == n - 1;
      final tp = LukisBantu.teks(
        label[i],
        11,
        akhir ? Palet.teks : Palet.redup,
        berat: akhir ? FontWeight.w700 : FontWeight.w500,
      );
      var dx = titik[i].dx - tp.width / 2;
      if (awal) dx = titik[i].dx;
      if (akhir && !awal) dx = titik[i].dx - tp.width;
      tp.paint(canvas, Offset(dx, dasar + 8));
      tp.dispose();
    }

    // ---------- Lencana titik terpilih (digambar paling atas) ----------
    for (var i = 0; i < n; i++) {
      final fokus = AnimasiGrafik.lerp(
          i == pil.lama ? 1 : 0, i == pil.baru ? 1 : 0, t);
      if (fokus <= 0) continue;
      LukisBantu.lencana(
        canvas,
        Offset.zero & size,
        '${fmt1(nilai[i])}$satuan · ${label[i]}',
        Offset(titik[i].dx, titik[i].dy - 24),
        fokus,
      );
    }
  }

  // Animasi ditangani lewat `repaint:`; painter hanya perlu digambar ulang
  // saat datanya berubah -> cukup bandingkan data.
  @override
  bool shouldRepaint(covariant _LukisGrafik lama) {
    return !listEquals(lama.nilai, nilai) ||
        !listEquals(lama.label, label) ||
        lama.warna != warna ||
        lama.satuan != satuan;
  }
}

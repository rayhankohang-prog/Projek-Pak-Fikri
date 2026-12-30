import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/who2007_bmi.dart';
import '../models/catatan.dart';
import '../theme/app_theme.dart';
import '../utils/gizi_anak.dart';
import '../utils/helper.dart';
import 'animasi_grafik.dart';
import 'bento_card.dart';

// Kurva pertumbuhan IMT menurut umur (WHO Reference 2007), seperti grafik yang
// dipakai posyandu dan puskesmas. Garis -3 sampai +3 SD dihitung dari tabel LMS
// yang sama dengan penilaian z-score, lalu titik pengukuran anak digambar di atasnya.
// Tampilan & animasi disamakan dengan grafik Latihan 7.2:
// - garis bantu putus-putus,
// - pita warna, garis SD, dan garis anak tumbuh bersamaan dari dasar
//   (1200 ms, easeOutCubic),
// - ketuk titik pengukuran: menebal, yang lain meredup, muncul lencana IMT.
class KurvaPertumbuhan extends StatefulWidget {
  final String gender;
  final List<Catatan> catatan;

  const KurvaPertumbuhan({
    super.key,
    required this.gender,
    required this.catatan,
  });

  @override
  State<KurvaPertumbuhan> createState() => _KurvaPertumbuhanState();
}

class _KurvaPertumbuhanState extends State<KurvaPertumbuhan>
    with TickerProviderStateMixin {
  static const double _tinggiGrafik = 250;

  late final MasukGrafik _masuk;
  late final PilihGrafik _pilih;
  bool _sudahMulai = false;
  Size _ukuran = Size.zero; // ukuran terakhir (untuk hit-test)

  // Dihitung ulang hanya saat data berubah (bukan tiap frame animasi).
  List<_Titik> _titik = const <_Titik>[];
  _DataKurva? _data;

  @override
  void initState() {
    super.initState();
    _masuk = MasukGrafik(this);
    _pilih = PilihGrafik(this);
    _siapkan();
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
  void didUpdateWidget(covariant KurvaPertumbuhan lama) {
    super.didUpdateWidget(lama);
    // Data berubah -> mulai lagi dari 0. Data sama persis -> tidak diulang.
    if (lama.gender != widget.gender ||
        _tanda(lama.catatan) != _tanda(widget.catatan)) {
      _siapkan();
      _putarUlang();
    }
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
      l.map((c) => Object.hash(c.id, c.bmi, c.usiaBulan, c.tanggal, c.anak)),
    );
  }

  void _putarUlang() {
    if (!mounted) return;
    _pilih.reset();
    _masuk.putar(context);
  }

  // Titik pengukuran anak, urut menurut umur lalu tanggal.
  List<_Titik> _hitungTitik() {
    final hasil = <_Titik>[];
    for (final c in widget.catatan) {
      final b = c.usiaBulan;
      if (!c.anak || b == null) continue;
      hasil.add(_Titik(b, c.bmi, parseTanggal(c.tanggal)));
    }
    hasil.sort((a, b) {
      final c = a.bulan.compareTo(b.bulan);
      if (c != 0) return c;
      final da = a.tanggal;
      final db = b.tanggal;
      if (da != null && db != null) return da.compareTo(db);
      return 0;
    });
    return hasil;
  }

  void _siapkan() {
    _titik = _hitungTitik();
    _data = _titik.isEmpty ? null : _DataKurva.hitung(widget.gender, _titik);
  }

  // ---------- Interaksi ----------
  void _ketuk(Offset lokal) {
    if (!_masuk.selesai) return; // abaikan saat masih tumbuh
    final data = _data;
    if (data == null || _ukuran.isEmpty) return;
    final peta = _Peta(_ukuran, data);

    // Titik pengukuran terdekat (maksimal 28 px dari ketukan).
    var terdekat = -1;
    var jarak = 28.0;
    for (var i = 0; i < _titik.length; i++) {
      final o = Offset(peta.px(_titik[i].bulan), peta.py(_titik[i].bmi));
      final d = (o - lokal).distance;
      if (d < jarak) {
        jarak = d;
        terdekat = i;
      }
    }
    _pilih.pilih(terdekat);
  }

  Widget _legenda(Color warna, String teks) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: warna,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          teks,
          style: GoogleFonts.plusJakartaSans(fontSize: 11, color: Palet.redup),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final titik = _titik;
    final data = _data;
    if (titik.isEmpty || data == null) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    final terakhir = titik.last;
    final z = GiziAnak.zscore(widget.gender, terakhir.bulan, terakhir.bmi);
    final kategori = GiziAnak.kategori(z);

    return BentoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.show_chart, size: 20, color: cs.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Kurva pertumbuhan',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            'IMT menurut umur · WHO Reference 2007',
            style: GoogleFonts.plusJakartaSans(fontSize: 11, color: Palet.redup),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: _tinggiGrafik,
            width: double.infinity,
            child: LayoutBuilder(
              builder: (context, batas) {
                _ukuran = Size(batas.maxWidth, _tinggiGrafik);
                return Semantics(
                  label: 'Kurva pertumbuhan IMT menurut umur, '
                      '${titik.length} pengukuran, terakhir IMT ${fmt1(terakhir.bmi)} '
                      'pada usia ${GiziAnak.labelUsia(terakhir.bulan)}',
                  child: RepaintBoundary(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapUp: (d) => _ketuk(d.localPosition),
                      child: CustomPaint(
                        size: Size.infinite,
                        painter: _LukisKurva(
                          data: data,
                          titik: titik,
                          warnaGaris: cs.primary,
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
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              _legenda(const Color(0xFFF59E0B), 'Gizi kurang'),
              _legenda(const Color(0xFF16A34A), 'Gizi baik (-2 sampai +1 SD)'),
              _legenda(const Color(0xFFEA580C), 'Gizi lebih'),
              _legenda(const Color(0xFFDC2626), 'Obesitas'),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Palet.mint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              'Pengukuran terakhir: IMT ${fmt1(terakhir.bmi)} pada usia ${GiziAnak.labelUsia(terakhir.bulan)}, z-score ${fmtZ(z)} ($kategori). ${titik.length > 1 ? 'Perhatikan arah garis: pertumbuhan yang sehat biasanya mengikuti kurva yang sama dari waktu ke waktu.' : 'Tambah pengukuran berkala agar arah pertumbuhan anak terlihat.'}',
              style: GoogleFonts.plusJakartaSans(fontSize: 12, height: 1.5, color: Palet.redup),
            ),
          ),
        ],
      ),
    );
  }
}

class _Titik {
  final int bulan;
  final double bmi;
  final DateTime? tanggal;
  const _Titik(this.bulan, this.bmi, this.tanggal);
}

const List<int> _zList = [-3, -2, -1, 0, 1, 2, 3];

// ---------------------------------------------------------------------
// Data kurva yang tidak bergantung ukuran layar: rentang umur, rentang IMT,
// dan nilai IMT tiap garis SD untuk tiap bulan. Dihitung sekali per data.
// ---------------------------------------------------------------------
class _DataKurva {
  final int lo; // umur awal sumbu X (bulan)
  final int hi; // umur akhir sumbu X (bulan)
  final double yMin;
  final double yMax;
  final Map<int, List<double>> kurva;

  const _DataKurva(this.lo, this.hi, this.yMin, this.yMax, this.kurva);

  double get rentang => (hi - lo).toDouble();
  double get rentangY => yMax - yMin;

  factory _DataKurva.hitung(String gender, List<_Titik> titik) {
    // Rentang umur: sekitar titik pengukuran, minimal 3 tahun, dalam batas tabel WHO
    var lo = titik.first.bulan - 12;
    var hi = titik.last.bulan + 12;
    if (hi - lo < 36) {
      final tengah = (lo + hi) ~/ 2;
      lo = tengah - 18;
      hi = tengah + 18;
    }
    if (lo < umurAwalTabelBulan) {
      hi += umurAwalTabelBulan - lo;
      lo = umurAwalTabelBulan;
    }
    if (hi > umurAkhirTabelBulan) {
      lo -= hi - umurAkhirTabelBulan;
      hi = umurAkhirTabelBulan;
    }
    if (lo < umurAwalTabelBulan) lo = umurAwalTabelBulan;

    // Nilai IMT tiap garis SD untuk tiap bulan
    final kurva = <int, List<double>>{};
    for (final z in _zList) {
      kurva[z] = [
        for (var b = lo; b <= hi; b++) GiziAnak.bmiPadaZ(gender, b, z.toDouble()),
      ];
    }

    var yMin = kurva[-3]!.reduce((a, b) => a < b ? a : b);
    var yMax = kurva[3]!.reduce((a, b) => a > b ? a : b);
    for (final t in titik) {
      if (t.bulan < lo || t.bulan > hi) continue;
      if (t.bmi < yMin) yMin = t.bmi;
      if (t.bmi > yMax) yMax = t.bmi;
    }
    yMin = (yMin - 0.5).floorToDouble();
    yMax = (yMax + 0.5).ceilToDouble();
    return _DataKurva(lo, hi, yMin, yMax, kurva);
  }
}

// ---------------------------------------------------------------------
// Peta koordinat untuk ukuran tertentu; dipakai painter & hit-test agar
// keduanya selalu sepakat.
// ---------------------------------------------------------------------
class _Peta {
  static const double kiri = 30.0;
  static const double kananRuang = 30.0;
  static const double atas = 8.0;
  static const double bawah = 26.0;

  final _DataKurva d;
  final double lebar;
  final double tinggi;

  _Peta(Size size, this.d)
      : lebar = size.width - kiri - kananRuang,
        tinggi = size.height - atas - bawah;

  double get dasar => atas + tinggi;

  double px(num bulan) => kiri + (bulan - d.lo) / d.rentang * lebar;

  double py(double v) => atas + (d.yMax - v) / d.rentangY * tinggi;
}

class _LukisKurva extends CustomPainter {
  final _DataKurva data;
  final List<_Titik> titik;
  final Color warnaGaris;
  final Animation<double> masuk;
  final Animation<double> pilihAnim;
  final ValueListenable<PilihanGrafik> pilihan;

  // `repaint:` membuat paint() dipanggil tiap tick animasi tanpa membangun
  // ulang widget (sama seperti grafik di Latihan 7.2).
  _LukisKurva({
    required this.data,
    required this.titik,
    required this.warnaGaris,
    required this.masuk,
    required this.pilihAnim,
    required this.pilihan,
  }) : super(repaint: Listenable.merge([masuk, pilihAnim, pilihan]));

  void _tulis(
    Canvas canvas,
    String t,
    Offset pos, {
    double ukuran = 10,
    Color? warna,
    FontWeight berat = FontWeight.w500,
    bool tengah = false,
    bool kanan = false,
  }) {
    final tp = LukisBantu.teks(t, ukuran, warna ?? Palet.redup, berat: berat);
    var dx = pos.dx;
    if (tengah) dx -= tp.width / 2;
    if (kanan) dx -= tp.width;
    tp.paint(canvas, Offset(dx, pos.dy - tp.height / 2));
    tp.dispose();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final m = _Peta(size, data);
    if (m.lebar <= 0 || m.tinggi <= 0) return;

    final p = masuk.value.clamp(0.0, 1.0).toDouble(); // progres isi
    final t = pilihAnim.value;
    final pil = pilihan.value;
    final adaPilihan =
        AnimasiGrafik.lerp(pil.lama >= 0 ? 1 : 0, pil.baru >= 0 ? 1 : 0, t);
    final lo = data.lo;
    final hi = data.hi;

    // Semua pita & garis tumbuh BERSAMAAN dari dasar ke posisi targetnya.
    double pyA(double v) => m.dasar - (m.dasar - m.py(v)) * p;

    // ---------- Garis bantu putus-putus dan angka sumbu IMT ----------
    final langkahY =
        data.rentangY > 14 ? 4.0 : (data.rentangY > 7 ? 2.0 : 1.0);
    final garis = Paint()
      ..color = LukisBantu.garisBantu
      ..strokeWidth = 1;
    for (var v = (data.yMin / langkahY).ceil() * langkahY;
        v <= data.yMax;
        v += langkahY) {
      final y = m.py(v);
      LukisBantu.garisPutusDatar(canvas, _Peta.kiri, _Peta.kiri + m.lebar, y, garis);
      _tulis(canvas, v.toStringAsFixed(0), Offset(_Peta.kiri - 6, y),
          ukuran: 11, kanan: true);
    }

    // ---------- Garis bantu tegak dan angka sumbu umur (tahun) ----------
    final langkahX = data.rentang > 96 ? 24 : 12;
    final mulai = ((lo + langkahX - 1) ~/ langkahX) * langkahX;
    for (var b = mulai; b <= hi; b += langkahX) {
      final x = m.px(b);
      LukisBantu.garisPutusTegak(canvas, x, _Peta.atas, m.dasar, garis);
      _tulis(canvas, '${b ~/ 12} th', Offset(x, m.dasar + 14),
          ukuran: 11, tengah: true);
    }

    canvas.save();
    canvas.clipRect(Rect.fromLTWH(_Peta.kiri, _Peta.atas, m.lebar, m.tinggi + 1));

    // ---------- Pita warna antar garis SD ----------
    Path pita(int zAtas, int zBawah) {
      final jalur = Path();
      final a = data.kurva[zAtas]!;
      final c = data.kurva[zBawah]!;
      for (var i = 0; i < a.length; i++) {
        final x = m.px(lo + i);
        if (i == 0) {
          jalur.moveTo(x, pyA(a[i]));
        } else {
          jalur.lineTo(x, pyA(a[i]));
        }
      }
      for (var i = c.length - 1; i >= 0; i--) {
        jalur.lineTo(m.px(lo + i), pyA(c[i]));
      }
      jalur.close();
      return jalur;
    }

    final alpha = Palet.gelap ? 70 : 48;
    void isi(int zAtas, int zBawah, Color warna) {
      canvas.drawPath(
        pita(zAtas, zBawah),
        Paint()..color = warna.withAlpha(alpha),
      );
    }

    isi(-2, -3, const Color(0xFFF59E0B)); // gizi kurang
    isi(1, -2, const Color(0xFF16A34A)); // gizi baik
    isi(2, 1, const Color(0xFFEA580C)); // gizi lebih
    isi(3, 2, const Color(0xFFDC2626)); // obesitas

    // ---------- Garis SD ----------
    for (final z in _zList) {
      final nilaiZ = data.kurva[z]!;
      final jalur = Path();
      for (var i = 0; i < nilaiZ.length; i++) {
        final x = m.px(lo + i);
        if (i == 0) {
          jalur.moveTo(x, pyA(nilaiZ[i]));
        } else {
          jalur.lineTo(x, pyA(nilaiZ[i]));
        }
      }
      final utama = z == 0;
      final tepiLuar = z.abs() == 3;
      canvas.drawPath(
        jalur,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = utama ? 2 : 1
          ..color = utama
              ? const Color(0xFF16A34A)
              : (tepiLuar
                  ? (z < 0 ? const Color(0xFFF59E0B) : const Color(0xFFDC2626))
                  : Palet.redup.withAlpha(120)),
      );
    }

    // ---------- Garis dan titik pengukuran anak ----------
    final posisi = <Offset>[
      for (final tt in titik) Offset(m.px(tt.bulan), pyA(tt.bmi)),
    ];
    if (posisi.length > 1) {
      final jalur = Path()..moveTo(posisi.first.dx, posisi.first.dy);
      for (final o in posisi.skip(1)) {
        jalur.lineTo(o.dx, o.dy);
      }
      canvas.drawPath(
        jalur,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeJoin = StrokeJoin.round
          ..color = warnaGaris,
      );
    }

    // Titik terpilih menebal 19% (sama dengan donut), lainnya meredup.
    final munculTitik = (p / 0.2).clamp(0.0, 1.0).toDouble();
    for (var i = 0; i < posisi.length; i++) {
      final akhir = i == posisi.length - 1;
      final fokus = AnimasiGrafik.lerp(
          i == pil.lama ? 1 : 0, i == pil.baru ? 1 : 0, t);
      final skala = 1 + AnimasiGrafik.tebalPilih * fokus;
      final a = munculTitik *
          (1 - AnimasiGrafik.redupPilih * adaPilihan * (1 - fokus));
      canvas.drawCircle(
        posisi[i],
        (akhir ? 7 : 5) * skala,
        Paint()..color = Palet.permukaan.withValues(alpha: a),
      );
      canvas.drawCircle(
        posisi[i],
        (akhir ? 5 : 3.5) * skala,
        Paint()..color = warnaGaris.withValues(alpha: a),
      );
    }
    canvas.restore();

    // ---------- Label SD di sisi kanan (fade-in setelah 25% progres) ----------
    final k = AnimasiGrafik.kLencana(p);
    if (k > 0) {
      for (final z in _zList) {
        final y = pyA(data.kurva[z]!.last);
        final label = z > 0 ? '+$z' : '$z';
        final utama = z == 0;
        _tulis(
          canvas,
          label,
          Offset(_Peta.kiri + m.lebar + 5, y),
          berat: utama ? FontWeight.w800 : FontWeight.w600,
          warna: (utama ? const Color(0xFF16A34A) : Palet.redup)
              .withValues(alpha: k),
        );
      }
    }

    // ---------- Lencana titik terpilih (digambar paling atas) ----------
    for (var i = 0; i < posisi.length; i++) {
      final fokus = AnimasiGrafik.lerp(
          i == pil.lama ? 1 : 0, i == pil.baru ? 1 : 0, t);
      if (fokus <= 0) continue;
      LukisBantu.lencana(
        canvas,
        Offset.zero & size,
        'IMT ${fmt1(titik[i].bmi)} · ${GiziAnak.labelUsia(titik[i].bulan)}',
        Offset(posisi[i].dx, posisi[i].dy - 24),
        fokus,
      );
    }
  }

  // Animasi ditangani lewat `repaint:`; painter hanya perlu digambar ulang
  // saat datanya berubah.
  @override
  bool shouldRepaint(covariant _LukisKurva lama) {
    return !identical(lama.data, data) ||
        lama.titik.length != titik.length ||
        lama.warnaGaris != warnaGaris ||
        (lama.titik.isNotEmpty &&
            titik.isNotEmpty &&
            (lama.titik.last.bmi != titik.last.bmi ||
                lama.titik.last.bulan != titik.last.bulan));
  }
}

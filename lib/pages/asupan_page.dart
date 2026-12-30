import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/tkpi_pangan.dart';
import '../models/asupan.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/helper.dart';
import '../widgets/angka_naik.dart';
import '../widgets/animasi_grafik.dart';
import '../widgets/bento_card.dart';
import '../widgets/cincin_kalori.dart';
import '../widgets/dialog_edit_asupan.dart';
import '../widgets/dialog_makanan_sendiri.dart';
import '../widgets/input_dekor.dart';
import '../widgets/parallax_header.dart';

// Menu "Makan": catatan makanan harian. Pengguna memilih makanan dari data TKPI,
// lalu aplikasi menghitung kalori terpakai dan sisanya terhadap target program.
class AsupanPage extends StatefulWidget {
  const AsupanPage({super.key});

  @override
  State<AsupanPage> createState() => _AsupanPageState();
}

class _AsupanPageState extends State<AsupanPage> {
  late DateTime _hari;

  @override
  void initState() {
    super.initState();
    _hari = _tanpaJam(DateTime.now());
  }

  static DateTime _tanpaJam(DateTime d) => DateTime(d.year, d.month, d.day);

  bool get _hariIni => _hari == _tanpaJam(DateTime.now());

  String get _labelHari {
    final sekarang = _tanpaJam(DateTime.now());
    if (_hari == sekarang) return 'Hari ini';
    if (_hari == sekarang.subtract(const Duration(days: 1))) return 'Kemarin';
    return formatTanggal(_hari);
  }

  void _geser(int hari) {
    final baru = _hari.add(Duration(days: hari));
    if (baru.isAfter(_tanpaJam(DateTime.now()))) return;
    setState(() => _hari = _tanpaJam(baru));
  }

  Future<void> _pilihTanggal() async {
    final sekarang = _tanpaJam(DateTime.now());
    final dipilih = await showDatePicker(
      context: context,
      initialDate: _hari,
      firstDate: DateTime(2020),
      lastDate: sekarang,
    );
    if (dipilih != null) setState(() => _hari = _tanpaJam(dipilih));
  }

  Future<void> _tambah(String waktu) async {
    final profil = AppState.instance.aktif;
    if (profil?.id == null) return;
    final pesan = ScaffoldMessenger.of(context);
    final tersimpan = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) => _PilihMakanan(
        waktu: waktu,
        tanggal: formatTanggal(_hari),
        profilId: profil!.id!,
      ),
    );
    if (tersimpan != null) {
      pesan.showSnackBar(SnackBar(content: Text('$tersimpan ditambahkan ke $waktu')));
    }
  }

  Future<void> _hapus(Asupan a) async {
    if (a.id == null) return;
    await AppState.instance.hapusAsupan(a.id!);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${a.nama} dihapus'),
        persist: false, // tetap hilang sendiri walau ada tombol
        // Urungkan: simpan lagi data yang sama
        action: SnackBarAction(
          label: 'Urungkan',
          onPressed: () => AppState.instance.simpanAsupan(a),
        ),
      ),
    );
  }

  Widget _barisTanggal() {
    return Row(
      children: [
        IconButton(
          onPressed: () => _geser(-1),
          icon: const Icon(Icons.chevron_left),
          tooltip: 'Hari sebelumnya',
        ),
        Expanded(
          child: GestureDetector(
            onTap: _pilihTanggal,
            behavior: HitTestBehavior.opaque,
            child: Column(
              children: [
                Text(
                  _labelHari,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  _hariIni ? formatTanggal(_hari) : 'Ketuk untuk pilih tanggal',
                  style: GoogleFonts.plusJakartaSans(fontSize: 11, color: Palet.redup),
                ),
              ],
            ),
          ),
        ),
        IconButton(
          onPressed: _hariIni ? null : () => _geser(1),
          icon: const Icon(Icons.chevron_right),
          tooltip: 'Hari berikutnya',
        ),
      ],
    );
  }

  Widget _kartuCincin({
    required double total,
    required int? target,
    required bool anak,
    required bool adaHitung,
  }) {
    final cs = Theme.of(context).colorScheme;
    final lebih = target != null && total > target;
    final warna = lebih ? const Color(0xFFEA580C) : cs.primary;
    final progres = (target == null || target <= 0) ? 0.0 : total / target;

    Widget tengah;
    if (target == null) {
      tengah = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AngkaNaik(
            nilai: total.round(),
            ikutPemicu: true,
            durasi: AnimasiGrafik.durasi,
            gaya: GoogleFonts.plusJakartaSans(fontSize: 28, fontWeight: FontWeight.w800),
          ),
          Text(
            'kkal terpakai',
            style: GoogleFonts.plusJakartaSans(fontSize: 12, color: Palet.redup),
          ),
        ],
      );
    } else {
      final sisa = (target - total).round();
      tengah = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            lebih ? 'Lebih' : 'Sisa',
            style: GoogleFonts.plusJakartaSans(fontSize: 12, color: Palet.redup),
          ),
          AngkaNaik(
            nilai: sisa.abs(),
            ikutPemicu: true,
            durasi: AnimasiGrafik.durasi,
            gaya: GoogleFonts.plusJakartaSans(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: lebih ? warna : null,
            ),
          ),
          Text(
            'kkal',
            style: GoogleFonts.plusJakartaSans(fontSize: 12, color: Palet.redup),
          ),
        ],
      );
    }

    Widget angka(String label, String nilai, {Color? warnaNilai}) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(fontSize: 12, color: Palet.redup),
          ),
          Text(
            nilai,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: warnaNilai,
            ),
          ),
        ],
      );
    }

    return BentoCard(
      child: Column(
        children: [
          Row(
            children: [
              CincinKalori(progres: progres, warna: warna, child: tengah),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    angka('Terpakai', '${fmtInt(total.round())} kkal'),
                    const SizedBox(height: 12),
                    if (target != null) ...[
                      angka('Target harian', '${fmtInt(target)} kkal'),
                      const SizedBox(height: 12),
                      angka(
                        'Tercapai',
                        '${(progres * 100).round()}%',
                        warnaNilai: lebih ? warna : null,
                      ),
                    ] else
                      Text(
                        anak
                            ? 'Anak tidak diberi target kalori.'
                            : 'Target belum ada.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          height: 1.4,
                          color: Palet.redup,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (target == null && !anak && !adaHitung) ...[
            const SizedBox(height: 12),
            Text(
              'Isi berat badan di menu Hitung dan pilih program di menu Program untuk mendapat target kalori harian.',
              style: GoogleFonts.plusJakartaSans(fontSize: 12, height: 1.5, color: Palet.redup),
            ),
          ],
          if (anak) ...[
            const SizedBox(height: 12),
            Text(
              'Untuk anak, fokus pada makanan beragam dan gizi seimbang. Kebutuhan energi anak berbeda tiap usia, jadi konsultasikan target ke tenaga kesehatan.',
              style: GoogleFonts.plusJakartaSans(fontSize: 12, height: 1.5, color: Palet.redup),
            ),
          ],
        ],
      ),
    );
  }

  Widget _makro(String label, double gram, IconData ikon) {
    return Expanded(
      child: SizedBox(
        height: 92,
        child: BentoStat(
          icon: ikon,
          label: label,
          value: '${fmt1(gram)} g',
        ),
      ),
    );
  }

  Widget _bagianWaktu(String waktu, List<Asupan> semua) {
    final isi = semua.where((a) => a.waktu == waktu).toList();
    final subtotal = isi.fold<double>(0, (t, a) => t + a.kkal);
    IconData ikon;
    switch (waktu) {
      case 'Sarapan':
        ikon = Icons.free_breakfast_outlined;
        break;
      case 'Makan siang':
        ikon = Icons.lunch_dining_outlined;
        break;
      case 'Makan malam':
        ikon = Icons.dinner_dining_outlined;
        break;
      default:
        ikon = Icons.cookie_outlined;
    }
    final cs = Theme.of(context).colorScheme;

    return BentoCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(ikon, size: 20, color: cs.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  waktu,
                  style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w800),
                ),
              ),
              Text(
                '${fmtInt(subtotal.round())} kkal',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Palet.redup,
                ),
              ),
              IconButton(
                onPressed: () => _tambah(waktu),
                icon: Icon(Icons.add_circle, color: cs.primary),
                tooltip: 'Tambah makanan untuk $waktu',
              ),
            ],
          ),
          if (isi.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 4, right: 8),
              child: Text(
                'Belum ada makanan dicatat.',
                style: GoogleFonts.plusJakartaSans(fontSize: 12, color: Palet.samar),
              ),
            )
          else
            for (final a in isi)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            a.nama,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${fmtInt(a.gram.round())} g · ${fmtInt(a.kkal.round())} kkal · P ${fmt1(a.protein)} · L ${fmt1(a.lemak)} · K ${fmt1(a.karbo)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(fontSize: 11, color: Palet.redup),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => editAsupan(context, a),
                      icon: Icon(Icons.edit_outlined, size: 20, color: Palet.samar),
                      tooltip: 'Ubah ${a.nama}',
                    ),
                    IconButton(
                      onPressed: () => _hapus(a),
                      icon: Icon(Icons.delete_outline, size: 20, color: Palet.samar),
                      tooltip: 'Hapus ${a.nama}',
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppState.instance,
      builder: (context, _) {
        final s = AppState.instance;
        final p = s.aktif;
        final anak = p?.anak ?? false;
        final daftar = s.asupanPada(_hari);
        final kkal = daftar.fold<double>(0, (t, a) => t + a.kkal);
        final protein = daftar.fold<double>(0, (t, a) => t + a.protein);
        final lemak = daftar.fold<double>(0, (t, a) => t + a.lemak);
        final karbo = daftar.fold<double>(0, (t, a) => t + a.karbo);
        final adaHitung = s.catatan.any((c) => !c.anak);

        return CustomScrollView(
          primary: false,
          slivers: [
            const ParallaxHeader(
              title: 'Makan',
              subtitle: 'Catat makanan dan pantau kalori harian',
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 130),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _barisTanggal(),
                    const SizedBox(height: 8),
                    _kartuCincin(
                      total: kkal,
                      target: s.targetKalori,
                      anak: anak,
                      adaHitung: adaHitung,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _makro('Protein', protein, Icons.egg_outlined),
                        const SizedBox(width: 10),
                        _makro('Lemak', lemak, Icons.water_drop_outlined),
                        const SizedBox(width: 10),
                        _makro('Karbohidrat', karbo, Icons.grain),
                      ],
                    ),
                    const SizedBox(height: 12),
                    for (final w in Asupan.daftarWaktu) ...[
                      _bagianWaktu(w, daftar),
                      const SizedBox(height: 12),
                    ],
                    const SizedBox(height: 2),
                    Text(
                      'Nilai gizi per 100 gram bahan berasal dari TKPI Kemenkes. Berat porsi hanya perkiraan, jadi hasilnya bukan angka pasti.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontStyle: FontStyle.italic,
                        color: Palet.samar,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// Lembar bawah untuk memilih makanan dan menentukan beratnya
class _PilihMakanan extends StatefulWidget {
  final String waktu;
  final String tanggal;
  final int profilId;

  const _PilihMakanan({
    required this.waktu,
    required this.tanggal,
    required this.profilId,
  });

  @override
  State<_PilihMakanan> createState() => _PilihMakananState();
}

class _PilihMakananState extends State<_PilihMakanan> {
  static const Map<String, String> _namaKelompok = {
    'pokok': 'Makanan pokok',
    'hewani': 'Lauk hewani',
    'nabati': 'Lauk nabati',
    'sayur': 'Sayur',
    'buah': 'Buah',
    'susu': 'Susu',
    'camilan': 'Camilan',
  };

  final _cari = TextEditingController();
  final _berat = TextEditingController();
  String _kelompok = 'semua';
  Pangan? _dipilih;
  bool _menyimpan = false;

  @override
  void dispose() {
    _cari.dispose();
    _berat.dispose();
    super.dispose();
  }

  List<Pangan> get _hasil {
    final kata = _cari.text.trim().toLowerCase();
    return daftarPangan.where((p) {
      if (_kelompok != 'semua' && p.kelompok != _kelompok) return false;
      if (kata.isEmpty) return true;
      return p.nama.toLowerCase().contains(kata);
    }).toList();
  }

  double? get _gram {
    final g = keAngka(_berat.text);
    if (g == null || g <= 0 || g > 2000) return null;
    return g;
  }

  void _pilih(Pangan p) {
    setState(() {
      _dipilih = p;
      _berat.text = p.porsi.toString();
    });
  }

  void _ubahBerat(int selisih) {
    final sekarang = keAngka(_berat.text) ?? 0;
    final baru = (sekarang + selisih).clamp(10, 2000).toDouble();
    setState(() => _berat.text = fmtInput(baru));
  }

  Future<void> _simpan() async {
    final p = _dipilih;
    final g = _gram;
    if (p == null || g == null || _menyimpan) return;
    setState(() => _menyimpan = true);
    await AppState.instance.simpanAsupan(
      Asupan(
        profilId: widget.profilId,
        tanggal: widget.tanggal,
        waktu: widget.waktu,
        kode: p.kode,
        nama: p.nama,
        gram: g,
        kkal: p.kkalUntuk(g),
        protein: p.protein * g / 100,
        lemak: p.lemak * g / 100,
        karbo: p.karbo * g / 100,
      ),
    );
    if (mounted) Navigator.pop(context, p.nama);
  }

  // Makanan yang tidak ada di daftar: diisi manual lalu disimpan
  Future<void> _tambahSendiri() async {
    final a = await isiMakananSendiri(
      context,
      profilId: widget.profilId,
      tanggal: widget.tanggal,
      waktu: widget.waktu,
    );
    if (a == null || !mounted) return;
    await AppState.instance.simpanAsupan(a);
    if (mounted) Navigator.pop(context, a.nama);
  }

  Widget _barisFilter() {
    final kunci = ['semua', ..._namaKelompok.keys];
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: kunci.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final k = kunci[i];
          return ChoiceChip(
            label: Text(k == 'semua' ? 'Semua' : _namaKelompok[k]!),
            selected: _kelompok == k,
            onSelected: (_) => setState(() => _kelompok = k),
          );
        },
      ),
    );
  }

  Widget _panelBerat(Pangan p) {
    final g = _gram;
    final cs = Theme.of(context).colorScheme;
    final kkal = g == null ? 0 : p.kkalUntuk(g);
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      decoration: BoxDecoration(
        color: Palet.mint,
        border: Border(top: BorderSide(color: Palet.mintTepi)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            p.nama,
            style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              IconButton.outlined(
                onPressed: () => _ubahBerat(-10),
                icon: const Icon(Icons.remove),
                tooltip: 'Kurangi 10 gram',
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _berat,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: formatAngka,
                  textAlign: TextAlign.center,
                  onChanged: (_) => setState(() {}),
                  decoration: dekorInput('Berat', suffix: 'gram'),
                ),
              ),
              const SizedBox(width: 10),
              IconButton.outlined(
                onPressed: () => _ubahBerat(10),
                icon: const Icon(Icons.add),
                tooltip: 'Tambah 10 gram',
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            g == null
                ? 'Isi berat antara 1 sampai 2.000 gram.'
                : '${fmtInt(kkal.round())} kkal · protein ${fmt1(p.protein * g / 100)} g · lemak ${fmt1(p.lemak * g / 100)} g · karbo ${fmt1(p.karbo * g / 100)} g',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              height: 1.4,
              color: g == null ? const Color(0xFFDC2626) : Palet.redup,
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: g == null || _menyimpan ? null : _simpan,
            icon: const Icon(Icons.check),
            label: Text('Simpan ke ${widget.waktu}'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              backgroundColor: cs.primary,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasil = _hasil;
    final dipilih = _dipilih;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Tambah ke ${widget.waktu}',
                    style: GoogleFonts.plusJakartaSans(fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                ),
                Text(
                  widget.tanggal,
                  style: GoogleFonts.plusJakartaSans(fontSize: 12, color: Palet.redup),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            child: TextField(
              controller: _cari,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.search,
              inputFormatters: [LengthLimitingTextInputFormatter(40)],
              decoration: dekorInput('Cari makanan', icon: Icons.search),
            ),
          ),
          _barisFilter(),
          TextButton.icon(
            onPressed: _tambahSendiri,
            icon: const Icon(Icons.edit_note),
            label: const Text('Tidak ada di daftar? Isi sendiri'),
          ),
          Expanded(
            child: hasil.isEmpty
                ? Center(
                    child: Text(
                      'Makanan tidak ditemukan.',
                      style: GoogleFonts.plusJakartaSans(color: Palet.redup),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: hasil.length,
                    itemBuilder: (context, i) {
                      final p = hasil[i];
                      final aktif = dipilih?.kode == p.kode;
                      return ListTile(
                        selected: aktif,
                        selectedTileColor: AppColors.primary.withAlpha(Palet.gelap ? 50 : 22),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        title: Text(
                          p.nama,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: Text(
                          '${_namaKelompok[p.kelompok]} · ${fmtInt(p.kkal.round())} kkal/100 g · porsi ${p.porsi} g',
                          style: GoogleFonts.plusJakartaSans(fontSize: 11, color: Palet.redup),
                        ),
                        trailing: aktif
                            ? Icon(Icons.check_circle, color: AppColors.primary)
                            : null,
                        onTap: () => _pilih(p),
                      );
                    },
                  ),
          ),
          if (dipilih != null) _panelBerat(dipilih),
        ],
      ),
    );
  }
}

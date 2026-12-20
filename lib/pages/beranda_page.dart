import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/catatan.dart';
import '../models/profil.dart';
import '../state/app_state.dart';
import '../utils/gizi_anak.dart';
import '../utils/helper.dart';
import '../widgets/animated_press_button.dart';
import '../widgets/bento_card.dart';
import '../widgets/hasil_anak_bento.dart';
import '../widgets/hasil_bento.dart';
import '../widgets/input_dekor.dart';
import '../widgets/parallax_header.dart';
import '../widgets/saran_anak_card.dart';
import '../theme/app_theme.dart';

class BerandaPage extends StatelessWidget {
  final VoidCallback onLanjutProgram;
  const BerandaPage({super.key, required this.onLanjutProgram});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppState.instance,
      builder: (context, _) {
        final p = AppState.instance.aktif;
        if (p == null) return const SizedBox.shrink();
        return CustomScrollView(
          primary: false,
          slivers: [
            ParallaxHeader(
              title: 'Hitung',
              subtitle: p.anak
                  ? 'Catat berat dan tinggi, lihat status gizi anak'
                  : 'Catat berat badan, lihat BMI dan kebutuhan kalorimu',
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 130),
              sliver: SliverToBoxAdapter(
                // key = id profil, supaya form dibuat ulang saat profil diganti
                child: _HitungForm(
                  key: ValueKey(p.id),
                  profil: p,
                  onLanjutProgram: onLanjutProgram,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HitungForm extends StatefulWidget {
  final Profil profil;
  final VoidCallback onLanjutProgram;
  const _HitungForm({
    super.key,
    required this.profil,
    required this.onLanjutProgram,
  });

  @override
  State<_HitungForm> createState() => _HitungFormState();
}

class _HitungFormState extends State<_HitungForm> {
  final _formKey = GlobalKey<FormState>();
  final _berat = TextEditingController();
  late final TextEditingController _tinggi;
  late String _aktivitas;
  DateTime _tanggal = DateTime.now();

  @override
  void initState() {
    super.initState();
    _tinggi = TextEditingController(text: fmtInput(widget.profil.tinggi));
    _aktivitas = widget.profil.aktivitas;
  }

  @override
  void dispose() {
    _berat.dispose();
    _tinggi.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2000),
      helpText: 'Tanggal pencatatan',
      lastDate: DateTime.now(),
    );
    if (d != null) setState(() => _tanggal = d);
  }

  void _pesan(String teks) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(teks)));
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    final p = widget.profil;
    if (p.id == null) return;

    final berat = keAngka(_berat.text)!;
    final tinggi = keAngka(_tinggi.text)!;
    final bulan = p.usiaBulanPada(_tanggal);

    if (bulan <= GiziAnak.batasBalitaBulan) {
      _pesan('Pada tanggal itu usia di bawah 5 tahun (balita), belum didukung.');
      return;
    }

    final Catatan c;
    if (bulan < GiziAnak.batasDewasaBulan) {
      // Mode anak: IMT menurut umur
      final status = GiziAnak.nilai(
        gender: p.gender,
        bulan: bulan,
        berat: berat,
        tinggiCm: tinggi,
      );
      c = Catatan(
        profilId: p.id!,
        tanggal: formatTanggal(_tanggal),
        berat: berat,
        tinggi: tinggi,
        usia: bulan ~/ 12,
        gender: p.gender,
        aktivitas: p.aktivitas,
        bmi: status.bmi,
        kategori: status.kategori,
        bmr: 0,
        kalori: 0,
        jenis: 'anak',
        usiaBulan: bulan,
        zscore: status.zscore,
      );
    } else {
      // Mode dewasa: BMI, BMR, kalori
      final usia = bulan ~/ 12;
      final bmi = Kalkulator.hitungBmi(berat, tinggi);
      final bmr = Kalkulator.hitungBmr(
        gender: p.gender,
        berat: berat,
        tinggi: tinggi,
        usia: usia,
      );
      final faktor = Kalkulator.faktorAktivitas[_aktivitas] ?? 1.2;
      c = Catatan(
        profilId: p.id!,
        tanggal: formatTanggal(_tanggal),
        berat: berat,
        tinggi: tinggi,
        usia: usia,
        gender: p.gender,
        aktivitas: _aktivitas,
        bmi: bmi,
        kategori: Kalkulator.kategori(bmi),
        bmr: bmr.round(),
        kalori: (bmr * faktor).round(),
      );
    }

    final state = AppState.instance;
    await state.simpanCatatan(c);

    // Ingat tinggi dan aktivitas terbaru agar form berikutnya sudah terisi
    if (tinggi != p.tinggi || (!p.anak && _aktivitas != p.aktivitas)) {
      await state.ubahProfil(
        p.copyWith(tinggi: tinggi, aktivitas: p.anak ? p.aktivitas : _aktivitas),
      );
    }
    if (!mounted) return;
    _berat.clear();
    _pesan('Data berhasil disimpan');
  }

  Widget _kartuProfil() {
    final state = AppState.instance;
    final p = widget.profil;
    final cs = Theme.of(context).colorScheme;
    return PopupMenuButton<Profil>(
      onSelected: (x) => state.pilihProfil(x),
      itemBuilder: (_) => state.profil
          .map((x) => PopupMenuItem<Profil>(value: x, child: Text(x.nama)))
          .toList(),
      child: BentoCard(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: cs.primary,
              child: Text(
                inisial(p.nama),
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.nama,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${p.gender} · ${p.labelUsia} · ${p.anak ? 'Mode Anak' : 'Mode Dewasa'}',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: Palet.redup,
                    ),
                  ),
                ],
              ),
            ),
            if (state.profil.length > 1)
              Icon(Icons.unfold_more, color: Palet.samar),
          ],
        ),
      ),
    );
  }

  Widget _hasil(Catatan terbaru) {
    final judul = Text(
      'Hasil terbaru · ${terbaru.tanggal}',
      style: GoogleFonts.plusJakartaSans(fontSize: 17, fontWeight: FontWeight.w800),
    );
    if (terbaru.anak) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 28),
          judul,
          const SizedBox(height: 12),
          HasilAnakBento(c: terbaru),
          const SizedBox(height: 12),
          SaranAnakCard(kategori: terbaru.kategori),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 28),
        judul,
        const SizedBox(height: 12),
        HasilBento(c: terbaru),
        const SizedBox(height: 16),
        AnimatedPressButton(
          label: 'Lanjut ke Program',
          icon: Icons.arrow_forward,
          onPressed: widget.onLanjutProgram,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final terbaru = AppState.instance.terbaru;
    final anak = widget.profil.anak;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _kartuProfil(),
          const SizedBox(height: 18),
          Text(
            'Data hari ini',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextFormField(
                  controller: _berat,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: formatAngka,
                  decoration: dekorInput('Berat', suffix: 'kg'),
                  validator: (v) {
                    final n = keAngka(v ?? '');
                    final minimal = anak ? 10.0 : 20.0;
                    final maksimal = anak ? 200.0 : 300.0;
                    if (n == null || n < minimal || n > maksimal) return 'Tidak valid';
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _tinggi,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: formatAngka,
                  decoration: dekorInput('Tinggi', suffix: 'cm'),
                  validator: (v) {
                    final n = keAngka(v ?? '');
                    final minimal = anak ? 80.0 : 100.0;
                    final maksimal = anak ? 220.0 : 250.0;
                    if (n == null || n < minimal || n > maksimal) return 'Tidak valid';
                    return null;
                  },
                ),
              ),
            ],
          ),
          if (!anak) ...[
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _aktivitas,
              decoration: dekorInput('Tingkat aktivitas', icon: Icons.directions_run),
              items: Kalkulator.faktorAktivitas.keys
                  .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                  .toList(),
              onChanged: (v) => setState(() => _aktivitas = v ?? _aktivitas),
            ),
          ],
          const SizedBox(height: 14),
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: _pilihTanggal,
            child: InputDecorator(
              decoration: dekorInput(
                'Tanggal pencatatan',
                icon: Icons.calendar_today_outlined,
              ),
              child: Text(
                formatTanggal(_tanggal),
                style: GoogleFonts.plusJakartaSans(fontSize: 15),
              ),
            ),
          ),
          const SizedBox(height: 22),
          AnimatedPressButton(
            label: anak ? 'Nilai dan Simpan' : 'Hitung dan Simpan',
            icon: Icons.calculate_outlined,
            onPressed: () {
              _simpan();
            },
          ),
          if (terbaru != null) _hasil(terbaru),
        ],
      ),
    );
  }
}

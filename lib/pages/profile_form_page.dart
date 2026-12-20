import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/profil.dart';
import '../state/app_state.dart';
import '../utils/gizi_anak.dart';
import '../utils/helper.dart';
import '../widgets/animated_press_button.dart';
import '../widgets/input_dekor.dart';
import '../theme/app_theme.dart';

// Dipakai untuk 3 keperluan: profil pertama (setelah welcome),
// menambah anggota keluarga, dan mengubah profil yang ada.
class ProfileFormPage extends StatefulWidget {
  final Profil? edit;
  final bool pertama;
  const ProfileFormPage({super.key, this.edit, this.pertama = false});

  @override
  State<ProfileFormPage> createState() => _ProfileFormPageState();
}

class _ProfileFormPageState extends State<ProfileFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nama;
  late final TextEditingController _tinggi;
  late String _gender;
  late String _aktivitas;
  DateTime? _lahir;
  String? _errLahir;

  @override
  void initState() {
    super.initState();
    final e = widget.edit;
    _nama = TextEditingController(text: e?.nama ?? '');
    _tinggi = TextEditingController(text: e == null ? '' : fmtInput(e.tinggi));
    _gender = e?.gender ?? 'Laki-laki';
    _aktivitas = e?.aktivitas ?? 'Ringan';
    _lahir = e?.tanggalLahir;
  }

  @override
  void dispose() {
    _nama.dispose();
    _tinggi.dispose();
    super.dispose();
  }

  String get _judul {
    if (widget.pertama) return 'Buat profilmu';
    return widget.edit == null ? 'Tambah anggota' : 'Ubah profil';
  }

  int? get _bulan {
    final l = _lahir;
    if (l == null) return null;
    return GiziAnak.hitungUsiaBulan(l, DateTime.now());
  }

  String get _infoUsia {
    final b = _bulan;
    if (b == null) return 'Pilih tanggal lahir. Usia menentukan mode: Anak (5-17 tahun) atau Dewasa (18 tahun ke atas).';
    if (b <= GiziAnak.batasBalitaBulan) {
      return 'Usia ${GiziAnak.labelUsia(b)}. Balita (di bawah 5 tahun) belum didukung.';
    }
    if (b < GiziAnak.batasDewasaBulan) {
      return 'Usia ${GiziAnak.labelUsia(b)}. Mode Anak: status gizi dinilai dengan IMT menurut umur.';
    }
    return 'Usia ${b ~/ 12} tahun. Mode Dewasa: BMI, kalori, dan program diet/bulking.';
  }

  Future<void> _pilihLahir() async {
    final sekarang = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _lahir ?? DateTime(sekarang.year - 20, 1, 1),
      firstDate: DateTime(sekarang.year - 120),
      lastDate: sekarang,
      helpText: 'Tanggal lahir',
    );
    if (d != null) {
      setState(() {
        _lahir = d;
        _errLahir = null;
      });
    }
  }

  Future<void> _simpan() async {
    final formOk = _formKey.currentState!.validate();
    final lahir = _lahir;
    String? err;
    if (lahir == null) {
      err = 'Tanggal lahir wajib diisi';
    } else {
      final b = GiziAnak.hitungUsiaBulan(lahir, DateTime.now());
      if (b <= GiziAnak.batasBalitaBulan) {
        err = 'Usia di bawah 5 tahun (balita) belum didukung';
      } else if (b > 120 * 12) {
        err = 'Tanggal lahir tidak valid';
      }
    }
    setState(() => _errLahir = err);
    if (!formOk || err != null || lahir == null) return;

    final nama = _nama.text.trim();
    final tinggi = keAngka(_tinggi.text)!;
    final usia = GiziAnak.hitungUsiaBulan(lahir, DateTime.now()) ~/ 12;
    final state = AppState.instance;

    if (widget.edit != null) {
      await state.ubahProfil(
        widget.edit!.copyWith(
          nama: nama,
          gender: _gender,
          usia: usia,
          tinggi: tinggi,
          aktivitas: _aktivitas,
          tanggalLahir: lahir,
        ),
      );
    } else {
      await state.tambahProfil(
        Profil(
          nama: nama,
          gender: _gender,
          usia: usia,
          tinggi: tinggi,
          aktivitas: _aktivitas,
          tanggalLahir: lahir,
        ),
      );
    }
    if (!mounted) return;
    if (Navigator.of(context).canPop()) Navigator.of(context).pop();
  }

  Widget _label(String teks) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        teks,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Palet.redup,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final b = _bulan;
    final anak = b != null && b < GiziAnak.batasDewasaBulan;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _judul,
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800),
        ),
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.pertama
                      ? 'Data ini dipakai untuk mengisi perhitungan otomatis. Kamu bisa menambah anggota keluarga nanti.'
                      : 'Data ini dipakai untuk mengisi perhitungan otomatis.',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    height: 1.5,
                    color: Palet.redup,
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _nama,
                  textCapitalization: TextCapitalization.words,
                  decoration: dekorInput('Nama', icon: Icons.person_outline),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
                ),
                const SizedBox(height: 16),
                _label('Jenis kelamin'),
                Wrap(
                  spacing: 10,
                  children: ['Laki-laki', 'Perempuan'].map((g) {
                    return ChoiceChip(
                      label: Text(g),
                      selected: _gender == g,
                      onSelected: (_) => setState(() => _gender = g),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: _pilihLahir,
                  child: InputDecorator(
                    decoration: dekorInput(
                      'Tanggal lahir',
                      icon: Icons.cake_outlined,
                    ).copyWith(errorText: _errLahir),
                    child: Text(
                      _lahir == null ? 'Pilih tanggal' : formatTanggal(_lahir!),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        color: _lahir == null ? Palet.samar : Palet.teks,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _infoUsia,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    height: 1.5,
                    color: Palet.redup,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _tinggi,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: formatAngka,
                  decoration: dekorInput('Tinggi badan', suffix: 'cm', icon: Icons.height),
                  validator: (v) {
                    final n = keAngka(v ?? '');
                    final minimal = anak ? 80.0 : 100.0;
                    final maksimal = anak ? 220.0 : 250.0;
                    if (n == null || n < minimal || n > maksimal) {
                      return 'Isi tinggi ${minimal.toInt()} - ${maksimal.toInt()} cm';
                    }
                    return null;
                  },
                ),
                if (!anak) ...[
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _aktivitas,
                    decoration: dekorInput(
                      'Tingkat aktivitas harian',
                      icon: Icons.directions_run,
                    ),
                    items: Kalkulator.faktorAktivitas.keys
                        .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                        .toList(),
                    onChanged: (v) => setState(() => _aktivitas = v ?? _aktivitas),
                  ),
                ],
                const SizedBox(height: 24),
                AnimatedPressButton(
                  label: 'Simpan',
                  icon: Icons.check_circle_outline,
                  onPressed: () {
                    _simpan();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

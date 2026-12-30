import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/catatan.dart';
import '../models/profil.dart';
import '../state/app_state.dart';
import '../utils/helper.dart';
import '../utils/proyeksi.dart';
import '../widgets/asisten_kartu.dart';
import '../widgets/bento_card.dart';
import '../widgets/input_dekor.dart';
import '../widgets/parallax_header.dart';
import '../widgets/proyeksi_program.dart';
import '../theme/app_theme.dart';

class ProgramPage extends StatelessWidget {
  final VoidCallback onKeHitung;
  const ProgramPage({super.key, required this.onKeHitung});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppState.instance,
      builder: (context, _) {
        final s = AppState.instance;
        final p = s.aktif;
        final c = s.terbaru;
        return CustomScrollView(
          primary: false,
          slivers: [
            const ParallaxHeader(
              title: 'Program',
              subtitle: 'Atur target diet, bulking, atau pertahankan berat badan',
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 130),
              sliver: SliverToBoxAdapter(
                child: (p == null || c == null || c.anak)
                    ? _Kosong(onKeHitung: onKeHitung)
                    : _ProgramBody(key: ValueKey(p.id), profil: p, catatan: c),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Kosong extends StatelessWidget {
  final VoidCallback onKeHitung;
  const _Kosong({required this.onKeHitung});

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(Icons.calculate_outlined, size: 44, color: Palet.samar),
          const SizedBox(height: 12),
          Text(
            'Hitung BMI dulu',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Program dihitung dari kebutuhan kalori harianmu, jadi isi data berat badan di menu Hitung lebih dulu.',
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              height: 1.5,
              color: Palet.redup,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: onKeHitung, child: const Text('Ke menu Hitung')),
        ],
      ),
    );
  }
}

class _ProgramBody extends StatefulWidget {
  final Profil profil;
  final Catatan catatan;
  const _ProgramBody({super.key, required this.profil, required this.catatan});

  @override
  State<_ProgramBody> createState() => _ProgramBodyState();
}

class _ProgramBodyState extends State<_ProgramBody> {
  late String _program;
  late String _intensitas;
  late final TextEditingController _target;
  double? _targetBerat;
  String? _errTarget;
  int? _durasi;
  DateTime? _mulai;

  @override
  void initState() {
    super.initState();
    _program = widget.profil.program;
    _intensitas = widget.profil.intensitas;
    _targetBerat = widget.profil.targetBerat;
    _durasi = widget.profil.durasiMinggu;
    _mulai = widget.profil.mulaiProgram;
    _target = TextEditingController(
      text: _targetBerat == null ? '' : fmtInput(_targetBerat!),
    );
  }

  @override
  void dispose() {
    _target.dispose();
    super.dispose();
  }

  Future<void> _simpanPilihan() {
    return AppState.instance.ubahProgram(
      program: _program,
      intensitas: _intensitas,
      targetBerat: _targetBerat,
      durasiMinggu: _durasi,
      mulaiProgram: _mulai,
    );
  }

  void _pilihProgram(String p) {
    setState(() {
      // Ganti program berarti hitungan minggu dimulai dari awal lagi
      if (p != _program) _mulai = null;
      _program = p;
    });
    _simpanPilihan();
  }

  void _pilihIntensitas(String i) {
    setState(() => _intensitas = i);
    _simpanPilihan();
  }

  void _pilihDurasi(int minggu) {
    setState(() => _durasi = minggu);
    _simpanPilihan();
  }

  void _mulaiHariIni() {
    setState(() => _mulai = DateTime.now());
    _simpanPilihan();
  }

  void _simpanTarget() {
    final teks = _target.text.trim();
    if (teks.isEmpty) {
      setState(() {
        _targetBerat = null;
        _errTarget = null;
      });
      _simpanPilihan();
      return;
    }
    final n = keAngka(teks);
    if (n == null || n < 20 || n > 300) {
      setState(() => _errTarget = 'Masukkan berat 20 - 300 kg');
      return;
    }
    setState(() {
      _targetBerat = n;
      _errTarget = null;
    });
    _simpanPilihan();
    FocusScope.of(context).unfocus();
  }

  Widget _tombolProgram(String nama, IconData icon) {
    final aktif = _program == nama;
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _pilihProgram(nama),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
          decoration: BoxDecoration(
            color: aktif ? cs.primary : Palet.permukaan,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: aktif ? cs.primary : Palet.tepi,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: aktif ? Colors.white : Palet.redup),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  nama,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: aktif ? Colors.white : Palet.teks,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _estimasi(HasilProgram h) {
    final t = _targetBerat;
    if (t == null) return '-';
    final minggu = mingguMenujuTarget(
      beratSekarang: widget.catatan.berat,
      targetBerat: t,
      kgPerMinggu: h.kgPerMinggu,
    );
    return minggu == null ? '-' : '$minggu minggu';
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.catatan;
    final cs = Theme.of(context).colorScheme;
    final h = Kalkulator.hitungProgram(
      kaloriHarian: c.kalori,
      bmr: c.bmr.toDouble(),
      bmi: c.bmi,
      program: _program,
      intensitas: _intensitas,
    );

    // Peringatan tambahan terkait target berat
    final peringatan = List<String>.from(h.peringatan);
    final t = _targetBerat;
    if (t != null) {
      final arah = t - c.berat;
      if (_program == 'Pertahankan' && arah.abs() > 0.5) {
        peringatan.add('Untuk mencapai target berat, pilih program Diet atau Bulking.');
      } else if (_program == 'Diet' && arah > 0) {
        peringatan.add('Target berat lebih tinggi dari berat sekarang, tidak sejalan dengan program Diet.');
      } else if (_program == 'Bulking' && arah < 0) {
        peringatan.add('Target berat lebih rendah dari berat sekarang, tidak sejalan dengan program Bulking.');
      }
    }

    // Satu daftar peringatan untuk seluruh halaman (program, target, dan proyeksi durasi)
    final d = _durasi;
    if (_program != 'Pertahankan' && d != null) {
      peringatan.addAll(Kalkulator.hitungProyeksi(
        beratSekarang: c.berat,
        tinggiCm: c.tinggi,
        program: _program,
        kgPerMinggu: h.kgPerMinggu,
        minggu: d,
        targetBerat: _targetBerat,
      ).peringatan);
    }
    final semuaPeringatan = peringatan.toSet().toList();

    final adjTeks = h.penyesuaian == 0
        ? 'Sama dengan kebutuhan harian'
        : '${h.penyesuaian > 0 ? '+' : '-'}${h.penyesuaian.abs()} kkal dari ${fmtInt(c.kalori)}';
    final kgTeks = h.kgPerMinggu == 0
        ? '0 kg'
        : '${h.kgPerMinggu > 0 ? '+' : '-'}${fmt1(h.kgPerMinggu.abs())} kg';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Pilih program',
          style: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _tombolProgram('Pertahankan', Icons.balance),
            const SizedBox(width: 10),
            _tombolProgram('Diet', Icons.trending_down),
            const SizedBox(width: 10),
            _tombolProgram('Bulking', Icons.trending_up),
          ],
        ),
        if (_program != 'Pertahankan') ...[
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            children: ['Ringan', 'Sedang'].map((i) {
              final nilai = Kalkulator.selisihIntensitas[i]!;
              return ChoiceChip(
                label: Text('$i (±$nilai kkal)'),
                selected: _intensitas == i,
                onSelected: (_) => _pilihIntensitas(i),
              );
            }).toList(),
          ),
        ],
        const SizedBox(height: 18),
        SizedBox(
          height: 92,
          child: BentoStat(
            icon: Icons.local_fire_department_outlined,
            label: 'Target kalori harian',
            value: '${fmtInt(h.target)} kkal',
            sub: adjTeks,
            color: cs.primary,
            textColor: Colors.white,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 92,
          child: Row(
            children: [
              Expanded(
                child: BentoStat(
                  icon: Icons.show_chart,
                  label: 'Per minggu',
                  value: kgTeks,
                  sub: 'perkiraan',
                ),
              ),
              const SizedBox(width: 10),
              // Kartu minggu: mengikuti chip "Durasi program" yang dipencet.
              // Kalau durasi belum dipilih, tampilkan perkiraan menuju target.
              Expanded(
                child: (_program != 'Pertahankan' && d != null)
                    ? BentoStat(
                        icon: Icons.schedule,
                        label: 'Durasi dipilih',
                        value: '$d minggu',
                        sub: _estimasi(h) == '-' ? null : 'target: ${_estimasi(h)}',
                      )
                    : BentoStat(
                        icon: Icons.schedule,
                        label: (_program != 'Pertahankan' && _durasi != null) ? 'Durasi dipilih' : 'Menuju target',
                        value: (_program != 'Pertahankan' && _durasi != null) ? '$_durasi minggu' : _estimasi(h),
                        sub: _targetBerat == null ? 'isi target berat' : ((_program != 'Pertahankan' && _durasi != null) ? 'target: ${_estimasi(h)}' : null),
                      ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        BentoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Target berat badan (opsional)',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _target,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: formatAngka,
                      decoration: dekorInput('Target', suffix: 'kg').copyWith(
                        errorText: _errTarget,
                      ),
                      onSubmitted: (_) => _simpanTarget(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: FilledButton(
                      onPressed: _simpanTarget,
                      child: const Text('Simpan'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (_program != 'Pertahankan')
          ProyeksiProgram(
            program: _program,
            berat: c.berat,
            tinggi: c.tinggi,
            kgPerMinggu: h.kgPerMinggu,
            targetBerat: _targetBerat,
            durasi: _durasi,
            mulai: _mulai,
            onDurasi: _pilihDurasi,
            onMulai: _mulaiHariIni,
            denganPeringatan: false,
          ),
        for (final w in semuaPeringatan) ...[
          const SizedBox(height: 12),
          BentoCard(
            color: Palet.peringatanLatar,
            borderColor: const Color(0xFFF59E0B),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.warning_amber_rounded, color: Color(0xFFD97706)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    w,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      height: 1.5,
                      color: Palet.peringatanTeks,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        const AsistenKartu(),
        const SizedBox(height: 14),
        Text(
          'Perkiraan perubahan berat memakai patokan 1 kg ≈ 7.700 kkal. Hasil tiap orang berbeda, dan aplikasi ini bukan pengganti saran tenaga kesehatan.',
          textAlign: TextAlign.center,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            fontStyle: FontStyle.italic,
            color: Palet.samar,
          ),
        ),
      ],
    );
  }
}

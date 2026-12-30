import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';
import '../db/database_helper.dart';
import '../models/asupan.dart';
import '../models/catatan.dart';
import '../models/profil.dart';
import '../utils/helper.dart';

// Penyimpan status aplikasi: profil keluarga, profil aktif, dan riwayat catatan.
// Pengaturan ringan (sudah welcome, profil aktif) disimpan di shared preferences,
// sedangkan data profil dan catatan disimpan di SQLite.
class AppState extends ChangeNotifier {
  AppState._();
  static final AppState instance = AppState._();

  SharedPreferences? _prefs;

  bool onboarded = false;
  bool memuat = false;
  List<Profil> profil = [];
  Profil? aktif;
  List<Catatan> catatan = [];
  List<Asupan> asupan = [];
  ThemeMode tema = ThemeMode.light; // bawaan: terang

  Catatan? get terbaru => catatan.isEmpty ? null : catatan.first;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    profil = await DatabaseHelper.instance.getProfil();
    final idAktif = _prefs!.getInt('aktif_id');
    onboarded = (_prefs!.getBool('onboarded') ?? false) && profil.isNotEmpty;
    switch (_prefs!.getString('tema')) {
      case 'terang':
        tema = ThemeMode.light;
        break;
      case 'gelap':
        tema = ThemeMode.dark;
        break;
      case 'sistem':
        tema = ThemeMode.system;
        break;
      default:
        tema = ThemeMode.light;
    }
    if (profil.isNotEmpty) {
      aktif = profil.firstWhere((p) => p.id == idAktif, orElse: () => profil.first);
    }
    await _muatCatatan();
    notifyListeners();
  }

  Future<void> _muatCatatan() async {
    final p = aktif;
    if (p == null || p.id == null) {
      catatan = [];
      asupan = [];
      return;
    }
    memuat = true;
    notifyListeners();
    final daftar = await DatabaseHelper.instance.getCatatan(p.id!);
    // Terbaru di atas menurut tanggal pencatatan (bukan urutan input), supaya
    // "terbaru" dan "perubahan berat" tetap benar saat mencatat tanggal lampau.
    daftar.sort((a, b) {
      final da = parseTanggal(a.tanggal);
      final dbb = parseTanggal(b.tanggal);
      if (da != null && dbb != null) {
        final c = dbb.compareTo(da);
        if (c != 0) return c;
      }
      return (b.id ?? 0).compareTo(a.id ?? 0);
    });
    catatan = daftar;
    asupan = await DatabaseHelper.instance.getAsupan(p.id!);
    memuat = false;
  }

  Future<void> _ingatAktif() async {
    final p = aktif;
    if (p?.id != null) await _prefs?.setInt('aktif_id', p!.id!);
  }

  // ---------- Profil
  Future<void> tambahProfil(Profil p) async {
    final id = await DatabaseHelper.instance.insertProfil(p);
    profil = await DatabaseHelper.instance.getProfil();
    aktif = profil.firstWhere((e) => e.id == id, orElse: () => profil.last);
    onboarded = true;
    await _prefs?.setBool('onboarded', true);
    await _ingatAktif();
    await _muatCatatan();
    notifyListeners();
  }

  Future<void> ubahProfil(Profil p) async {
    await DatabaseHelper.instance.updateProfil(p);
    profil = await DatabaseHelper.instance.getProfil();
    if (aktif?.id == p.id) {
      aktif = profil.firstWhere((e) => e.id == p.id, orElse: () => profil.first);
    }
    notifyListeners();
  }

  Future<void> pilihProfil(Profil p) async {
    aktif = p;
    await _ingatAktif();
    await _muatCatatan();
    notifyListeners();
  }

  Future<void> hapusProfil(Profil p) async {
    if (p.id == null) return;
    await DatabaseHelper.instance.deleteProfil(p.id!);
    profil = await DatabaseHelper.instance.getProfil();
    if (profil.isEmpty) {
      aktif = null;
      onboarded = false;
      await _prefs?.setBool('onboarded', false);
      catatan = [];
      asupan = [];
    } else if (aktif?.id == p.id) {
      aktif = profil.first;
      await _ingatAktif();
      await _muatCatatan();
    }
    notifyListeners();
  }

  Future<void> ubahProgram({
    required String program,
    required String intensitas,
    double? targetBerat,
    int? durasiMinggu,
    DateTime? mulaiProgram,
  }) async {
    final p = aktif;
    if (p == null) return;
    await ubahProfil(
      p.copyWith(
        program: program,
        intensitas: intensitas,
        targetBerat: targetBerat,
        hapusTarget: targetBerat == null,
        durasiMinggu: durasiMinggu,
        mulaiProgram: mulaiProgram,
        hapusMulai: mulaiProgram == null,
      ),
    );
  }

  // ---------- Catatan
  Future<void> simpanCatatan(Catatan c) async {
    await DatabaseHelper.instance.insertCatatan(c);
    await _muatCatatan();
    notifyListeners();
  }

  Future<void> hapusCatatan(int id) async {
    await DatabaseHelper.instance.deleteCatatan(id);
    await _muatCatatan();
    notifyListeners();
  }

  // ---------- Ubah data (dipanggil dari dialog edit)
  Future<void> ubahCatatan(Catatan c) async {
    await DatabaseHelper.instance.updateCatatan(c);
    await _muatCatatan();
    notifyListeners();
  }

  Future<void> ubahAsupan(Asupan a) async {
    await DatabaseHelper.instance.updateAsupan(a);
    await _muatCatatan();
    notifyListeners();
  }

  // ---------- Cadangan (dipanggil dari menu Profil)
  Future<String> eksporData() => DatabaseHelper.instance.ekspor();

  Future<bool> imporData(String teks) async {
    try {
      await DatabaseHelper.instance.impor(teks);
    } catch (_) {
      return false;
    }
    await init(); // muat ulang profil dan catatan
    return true;
  }

  // ---------- Tampilan (terang / gelap / ikuti sistem)
  Future<void> ubahTema(ThemeMode mode) async {
    tema = mode;
    final nilai = mode == ThemeMode.light
        ? 'terang'
        : mode == ThemeMode.dark
            ? 'gelap'
            : 'sistem';
    await _prefs?.setString('tema', nilai);
    notifyListeners();
  }

  // ---------- Asupan makanan harian
  List<Asupan> asupanPada(DateTime hari) {
    final t = formatTanggal(hari);
    return asupan.where((a) => a.tanggal == t).toList().reversed.toList();
  }

  // Target kalori harian dari program profil aktif. Null untuk anak (tidak ada
  // target kalori) atau bila belum ada penghitungan dewasa di menu Hitung.
  int? get targetKalori {
    final p = aktif;
    if (p == null || p.anak) return null;
    Catatan? c;
    for (final x in catatan) {
      if (!x.anak) {
        c = x;
        break;
      }
    }
    if (c == null) return null;
    return Kalkulator.hitungProgram(
      kaloriHarian: c.kalori,
      bmr: c.bmr.toDouble(),
      bmi: c.bmi,
      program: p.program,
      intensitas: p.intensitas,
    ).target;
  }

  Future<void> simpanAsupan(Asupan a) async {
    await DatabaseHelper.instance.insertAsupan(a);
    final p = aktif;
    if (p?.id != null) {
      asupan = await DatabaseHelper.instance.getAsupan(p!.id!);
    }
    notifyListeners();
  }

  Future<void> hapusAsupan(int id) async {
    await DatabaseHelper.instance.deleteAsupan(id);
    final p = aktif;
    if (p?.id != null) {
      asupan = await DatabaseHelper.instance.getAsupan(p!.id!);
    }
    notifyListeners();
  }
}

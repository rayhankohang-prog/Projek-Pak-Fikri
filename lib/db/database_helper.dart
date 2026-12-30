import 'dart:convert';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import '../models/asupan.dart';
import '../models/catatan.dart';
import '../models/profil.dart';

// Penyimpanan data profil dan catatan.
//
// - Android dan iOS: database SQLite (sqflite).
// - Web, Windows, Linux, macOS: sqflite tidak tersedia, jadi data disimpan
//   sebagai JSON di shared preferences. Data tetap ada setelah aplikasi
//   ditutup atau halaman di-refresh.
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();
  static Database? _db;

  static bool get _pakaiPrefs =>
      kIsWeb ||
      (defaultTargetPlatform != TargetPlatform.android &&
          defaultTargetPlatform != TargetPlatform.iOS);

  // ---------- Penyimpanan cadangan (shared preferences)
  static const _kProfil = 'store_profil';
  static const _kCatatan = 'store_catatan';
  static const _kIdProfil = 'store_id_profil';
  static const _kIdCatatan = 'store_id_catatan';
  static const _kAsupan = 'store_asupan';
  static const _kIdAsupan = 'store_id_asupan';

  static SharedPreferences? _prefs;
  static List<Profil>? _profilMem;
  static List<Catatan>? _catatanMem;
  static List<Asupan>? _asupanMem;
  static int _idProfil = 1;
  static int _idCatatan = 1;
  static int _idAsupan = 1;

  Future<void> _muatPrefs() async {
    if (_profilMem != null && _catatanMem != null && _asupanMem != null) return;
    final prefs = _prefs ??= await SharedPreferences.getInstance();
    _idProfil = prefs.getInt(_kIdProfil) ?? 1;
    _idCatatan = prefs.getInt(_kIdCatatan) ?? 1;
    _idAsupan = prefs.getInt(_kIdAsupan) ?? 1;
    _profilMem = _bacaDaftar(prefs.getString(_kProfil), Profil.fromMap);
    _catatanMem = _bacaDaftar(prefs.getString(_kCatatan), Catatan.fromMap);
    _asupanMem = _bacaDaftar(prefs.getString(_kAsupan), Asupan.fromMap);
  }

  static List<T> _bacaDaftar<T>(
    String? json,
    T Function(Map<String, dynamic>) dariMap,
  ) {
    if (json == null || json.isEmpty) return <T>[];
    try {
      final data = jsonDecode(json) as List<dynamic>;
      return data
          .map((e) => dariMap(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      // Data rusak tidak boleh membuat aplikasi gagal dibuka
      return <T>[];
    }
  }

  Future<void> _simpanPrefs() async {
    final prefs = _prefs ??= await SharedPreferences.getInstance();
    await prefs.setString(
      _kProfil,
      jsonEncode(_profilMem!.map((e) => e.toMap()).toList()),
    );
    await prefs.setString(
      _kCatatan,
      jsonEncode(_catatanMem!.map((e) => e.toMap()).toList()),
    );
    await prefs.setString(
      _kAsupan,
      jsonEncode(_asupanMem!.map((e) => e.toMap()).toList()),
    );
    await prefs.setInt(_kIdAsupan, _idAsupan);
    await prefs.setInt(_kIdProfil, _idProfil);
    await prefs.setInt(_kIdCatatan, _idCatatan);
  }

  // ---------- SQLite
  Future<Database> get database async {
    _db ??= await _buka();
    return _db!;
  }

  Future<Database> _buka() async {
    final path = join(await getDatabasesPath(), 'pantau_bmi.db');
    return openDatabase(
      path,
      version: 4,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE profil(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nama TEXT NOT NULL,
            gender TEXT NOT NULL,
            usia INTEGER NOT NULL,
            tinggi REAL NOT NULL,
            aktivitas TEXT NOT NULL,
            program TEXT NOT NULL,
            intensitas TEXT NOT NULL,
            target_berat REAL,
            tanggal_lahir TEXT,
            durasi_minggu INTEGER,
            mulai_program TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE catatan(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            profil_id INTEGER NOT NULL,
            tanggal TEXT NOT NULL,
            berat REAL NOT NULL,
            tinggi REAL NOT NULL,
            usia INTEGER NOT NULL,
            gender TEXT NOT NULL,
            aktivitas TEXT NOT NULL,
            bmi REAL NOT NULL,
            kategori TEXT NOT NULL,
            bmr INTEGER NOT NULL,
            kalori INTEGER NOT NULL,
            jenis TEXT NOT NULL DEFAULT 'dewasa',
            usia_bulan INTEGER,
            zscore REAL
          )
        ''');
        await _buatTabelAsupan(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE profil ADD COLUMN tanggal_lahir TEXT');
          await db.execute("ALTER TABLE catatan ADD COLUMN jenis TEXT NOT NULL DEFAULT 'dewasa'");
          await db.execute('ALTER TABLE catatan ADD COLUMN usia_bulan INTEGER');
          await db.execute('ALTER TABLE catatan ADD COLUMN zscore REAL');
        }
        if (oldVersion < 3) {
          await _buatTabelAsupan(db);
        }
        if (oldVersion < 4) {
          await db.execute('ALTER TABLE profil ADD COLUMN durasi_minggu INTEGER');
          await db.execute('ALTER TABLE profil ADD COLUMN mulai_program TEXT');
        }
      },
    );
  }

  Future<void> _buatTabelAsupan(Database db) async {
    await db.execute('''
      CREATE TABLE asupan(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        profil_id INTEGER NOT NULL,
        tanggal TEXT NOT NULL,
        waktu TEXT NOT NULL,
        kode TEXT NOT NULL,
        nama TEXT NOT NULL,
        gram REAL NOT NULL,
        kkal REAL NOT NULL,
        protein REAL NOT NULL,
        lemak REAL NOT NULL,
        karbo REAL NOT NULL
      )
    ''');
  }

  // ---------- Profil
  Future<int> insertProfil(Profil p) async {
    if (_pakaiPrefs) {
      await _muatPrefs();
      final id = _idProfil++;
      _profilMem!.add(Profil.fromMap({...p.toMap(), 'id': id}));
      await _simpanPrefs();
      return id;
    }
    final db = await database;
    return db.insert('profil', p.toMap());
  }

  Future<void> updateProfil(Profil p) async {
    if (_pakaiPrefs) {
      await _muatPrefs();
      final i = _profilMem!.indexWhere((e) => e.id == p.id);
      if (i >= 0) _profilMem![i] = p;
      await _simpanPrefs();
      return;
    }
    final db = await database;
    await db.update('profil', p.toMap(), where: 'id = ?', whereArgs: [p.id]);
  }

  Future<List<Profil>> getProfil() async {
    if (_pakaiPrefs) {
      await _muatPrefs();
      return List<Profil>.from(_profilMem!);
    }
    final db = await database;
    final rows = await db.query('profil', orderBy: 'id ASC');
    return rows.map((e) => Profil.fromMap(e)).toList();
  }

  Future<void> deleteProfil(int id) async {
    if (_pakaiPrefs) {
      await _muatPrefs();
      _profilMem!.removeWhere((e) => e.id == id);
      _catatanMem!.removeWhere((e) => e.profilId == id);
      _asupanMem!.removeWhere((e) => e.profilId == id);
      await _simpanPrefs();
      return;
    }
    final db = await database;
    await db.delete('catatan', where: 'profil_id = ?', whereArgs: [id]);
    await db.delete('asupan', where: 'profil_id = ?', whereArgs: [id]);
    await db.delete('profil', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- Catatan
  Future<int> insertCatatan(Catatan c) async {
    if (_pakaiPrefs) {
      await _muatPrefs();
      final id = _idCatatan++;
      _catatanMem!.add(Catatan.fromMap({...c.toMap(), 'id': id}));
      await _simpanPrefs();
      return id;
    }
    final db = await database;
    return db.insert('catatan', c.toMap());
  }

  // Semua catatan milik satu profil (id terbesar di atas)
  Future<List<Catatan>> getCatatan(int profilId) async {
    if (_pakaiPrefs) {
      await _muatPrefs();
      final hasil = _catatanMem!.where((e) => e.profilId == profilId).toList();
      return hasil.reversed.toList();
    }
    final db = await database;
    final rows = await db.query(
      'catatan',
      where: 'profil_id = ?',
      whereArgs: [profilId],
      orderBy: 'id DESC',
    );
    return rows.map((e) => Catatan.fromMap(e)).toList();
  }

  Future<void> deleteCatatan(int id) async {
    if (_pakaiPrefs) {
      await _muatPrefs();
      _catatanMem!.removeWhere((e) => e.id == id);
      await _simpanPrefs();
      return;
    }
    final db = await database;
    await db.delete('catatan', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- Ubah data (dipakai dialog edit di menu Riwayat dan Makan)
  Future<void> updateCatatan(Catatan c) async {
    if (_pakaiPrefs) {
      await _muatPrefs();
      final i = _catatanMem!.indexWhere((e) => e.id == c.id);
      if (i >= 0) _catatanMem![i] = c;
      await _simpanPrefs();
      return;
    }
    final db = await database;
    await db.update('catatan', c.toMap(), where: 'id = ?', whereArgs: [c.id]);
  }

  Future<void> updateAsupan(Asupan a) async {
    if (_pakaiPrefs) {
      await _muatPrefs();
      final i = _asupanMem!.indexWhere((e) => e.id == a.id);
      if (i >= 0) _asupanMem![i] = a;
      await _simpanPrefs();
      return;
    }
    final db = await database;
    await db.update('asupan', a.toMap(), where: 'id = ?', whereArgs: [a.id]);
  }

  // ---------- Cadangan (dipakai kartu Cadangan data di menu Profil)
  Future<String> ekspor() async {
    final profil = await getProfil();
    final catatan = <Catatan>[];
    final asupan = <Asupan>[];
    for (final p in profil) {
      // Dibalik supaya urutan lama ke baru tetap sama saat dipulihkan
      catatan.addAll((await getCatatan(p.id!)).reversed);
      asupan.addAll((await getAsupan(p.id!)).reversed);
    }
    return jsonEncode({
      'profil': profil.map((e) => e.toMap()).toList(),
      'catatan': catatan.map((e) => e.toMap()).toList(),
      'asupan': asupan.map((e) => e.toMap()).toList(),
    });
  }

  // Mengganti semua data. Melempar error bila teks tidak valid,
  // dan data lama tidak disentuh karena dibaca seluruhnya lebih dulu.
  Future<void> impor(String teks) async {
    final data = jsonDecode(teks) as Map<String, dynamic>;
    List<T> baca<T>(String kunci, T Function(Map<String, dynamic>) dariMap) =>
        (data[kunci] as List)
            .map((e) => dariMap(Map<String, dynamic>.from(e as Map)))
            .toList();
    final profil = baca('profil', Profil.fromMap);
    final catatan = baca('catatan', Catatan.fromMap);
    final asupan = baca('asupan', Asupan.fromMap);
    if (profil.isEmpty) throw const FormatException('Cadangan kosong');

    if (_pakaiPrefs) {
      await _muatPrefs();
      int berikut(Iterable<int?> id) =>
          id.fold<int>(0, (m, x) => (x ?? 0) > m ? x! : m) + 1;
      _profilMem = profil;
      _catatanMem = catatan;
      _asupanMem = asupan;
      _idProfil = berikut(profil.map((e) => e.id));
      _idCatatan = berikut(catatan.map((e) => e.id));
      _idAsupan = berikut(asupan.map((e) => e.id));
      await _simpanPrefs();
      return;
    }
    final db = await database;
    // Transaksi: bila satu baris gagal, semua dibatalkan
    await db.transaction((t) async {
      for (final tabel in ['profil', 'catatan', 'asupan']) {
        await t.delete(tabel);
      }
      for (final p in profil) {
        await t.insert('profil', p.toMap());
      }
      for (final c in catatan) {
        await t.insert('catatan', c.toMap());
      }
      for (final a in asupan) {
        await t.insert('asupan', a.toMap());
      }
    });
  }

  // ---------- Asupan (catatan makanan harian)
  Future<int> insertAsupan(Asupan a) async {
    if (_pakaiPrefs) {
      await _muatPrefs();
      final id = _idAsupan++;
      _asupanMem!.add(Asupan.fromMap({...a.toMap(), 'id': id}));
      await _simpanPrefs();
      return id;
    }
    final db = await database;
    return db.insert('asupan', a.toMap());
  }

  // Semua asupan milik satu profil (id terbesar di atas)
  Future<List<Asupan>> getAsupan(int profilId) async {
    if (_pakaiPrefs) {
      await _muatPrefs();
      final hasil = _asupanMem!.where((e) => e.profilId == profilId).toList();
      return hasil.reversed.toList();
    }
    final db = await database;
    final rows = await db.query(
      'asupan',
      where: 'profil_id = ?',
      whereArgs: [profilId],
      orderBy: 'id DESC',
    );
    return rows.map((e) => Asupan.fromMap(e)).toList();
  }

  Future<void> deleteAsupan(int id) async {
    if (_pakaiPrefs) {
      await _muatPrefs();
      _asupanMem!.removeWhere((e) => e.id == id);
      await _simpanPrefs();
      return;
    }
    final db = await database;
    await db.delete('asupan', where: 'id = ?', whereArgs: [id]);
  }
}

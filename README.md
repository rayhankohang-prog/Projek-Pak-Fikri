# Pantau BMI (perhitungan_bmi)

Aplikasi Flutter untuk menghitung BMI dan kebutuhan kalori harian, dengan program
diet/bulking dan profil keluarga. Mendukung mode Dewasa (18 tahun ke atas) dan mode Anak (5-17 tahun).
Balita (di bawah 5 tahun) belum didukung.

## Fitur Tahap 1
- Halaman welcome (muncul sekali) dan profil lokal untuk diri sendiri dan anggota keluarga
- Menu Hitung: BMI, kategori, BMR (Mifflin-St Jeor), kalori harian, rentang berat sehat (tampilan bento)
- Menu Riwayat: ringkasan, filter kategori, hapus catatan (per profil)
- Menu Program: Pertahankan / Diet / Bulking, intensitas ringan (±250 kkal) atau sedang (±500 kkal),
  target berat, perkiraan perubahan berat per minggu, dan batas aman
- Menu Profil: ganti/tambah/ubah/hapus profil, rumus, dan info pengembang
- Navigasi melayang bergaya liquid glass
- Asisten Gizi (chat) berbasis aturan, tanpa internet: ide menu sehari sesuai target kalori (dewasa), camilan, sumber protein,
  Isi Piringku, tips diet/bulking aman, dan menu serta saran umum untuk anak. Dibuka dari menu Program (dewasa) atau Saran (anak).
  Pertanyaan medis (obat, suplemen, penyakit) diarahkan ke tenaga kesehatan; untuk anak tidak ada saran diet atau kalori.
- Halaman Tentang aplikasi (dari menu Profil): rumus, standar, sumber data, dan pengembang

- Menu Makan: catatan makanan harian dari data TKPI, kalori dan protein/lemak/karbo, sisa terhadap target program.

## Pembaruan 1.3.0
- Menu Makan (catatan asupan harian).
- Catatan BMI dan makanan bisa diubah; hapus makanan bisa diurungkan.
- Cadangkan dan pulihkan data lewat teks (menu Profil).

## Mode Anak (5-17 tahun)
- Mode ditentukan otomatis dari tanggal lahir di profil.
- Status gizi dinilai dengan IMT menurut umur (IMT/U) berupa z-score, memakai tabel WHO Reference 2007
  (data resmi dari github.com/WorldHealthOrganization/anthroplus) dan kategori Permenkes No. 2 Tahun 2020:
  gizi buruk < -3 SD, gizi kurang -3 s.d. < -2 SD, gizi baik -2 s.d. +1 SD, gizi lebih > +1 s.d. +2 SD, obesitas > +2 SD.
- Tidak ada program diet atau bulking dan tidak ada target kalori untuk anak. Menu ketiga bernama Saran:
  saran umum sesuai status, dan anjuran ke puskesmas/dokter/klinik bila status tidak normal.
- Hasilnya penapisan awal, bukan diagnosis.

## Batas aman pada program (dewasa)
- Target diet tidak boleh di bawah BMR (otomatis dinaikkan dan diberi peringatan)
- Diet saat BMI kurus, dan bulking saat BMI gemuk/obesitas, diberi peringatan
- Perubahan berat lebih dari 1 kg per minggu diberi peringatan

## Model AI (opsional)
Pertanyaan bebas diteruskan ke Gemini API. Buat kunci di https://aistudio.google.com/apikey, simpan di
`kunci.json` pada folder proyek: `{"GEMINI_API_KEY": "kuncimu"}`, lalu jalankan
`flutter run`. File `kunci.json` wajib ada saat build (boleh berisi `{}` bila tanpa AI), dan ikut tertanam di aplikasi.
Tanpa kunci, chat tetap berjalan dengan aturan lokal. Pertanyaan dan data BMI dikirim ke Google.

## Data asisten gizi
- Makanan jadi (`lib/data/makanan_jadi.dart`): sebagian dari TKPI (per 100 gram). Yang tidak ada di TKPI
  (ayam geprek, dimsum, seblak, dan lain-lain) memakai perkiraan per porsi dari Hello Sehat, Halodoc,
  Alodokter, IDN Times, dan Hipwee; bukan data resmi.
- Nilai gizi makanan dari Tabel Komposisi Pangan Indonesia (TKPI) Kemenkes, lewat transkripsi
  github.com/mikhakhaldea/tkpisqlite (MIT) yang sudah dicocokkan dengan angka TKPI dari sumber lain.
- Pedoman Isi Piringku (Kemenkes): separuh piring sayur dan buah, 8 gelas air per hari, batas gula 4 sdm, garam 1 sdt, lemak 5 sdm.
- Mesin jawaban dipisah lewat antarmuka `MesinChat` (lib/chat/mesin_chat.dart), sehingga nanti dapat diganti mesin AI
  lewat REST API tanpa mengubah tampilan chat.

## Pembaruan 1.2.0
- Grafik perkembangan berat badan dan BMI/IMT di menu Riwayat (tanpa package tambahan).
- Skala BMI berwarna (dewasa) dan skala z-score (anak) dengan penanda posisi hasil.
- Penyimpanan data kini berfungsi di semua platform: Android/iOS memakai SQLite,
  sedangkan web dan Windows memakai penyimpanan lokal (data tidak hilang saat refresh).
- Font Plus Jakarta Sans disertakan di folder `google_fonts/`, jadi tampilan sama tanpa internet.
- Tema terpusat (`lib/theme/app_theme.dart`), kalender berbahasa Indonesia, ikon aplikasi baru.
- Riwayat diurutkan menurut tanggal pencatatan, sehingga "terbaru" dan "perubahan berat" tetap benar
  saat mencatat tanggal lampau.
- Kolom angka hanya menerima angka, koma, dan titik. Izin INTERNET ditambahkan untuk build rilis Android.

## Cara menjalankan
1. Pasang Flutter SDK (https://docs.flutter.dev/get-started/install), lalu cek dengan `flutter doctor`.
2. Buka terminal di folder `perhitungan_bmi` ini, lalu jalankan:

```
flutter pub get
flutter run
```

   Folder android, web, dan windows sudah ada. Bila butuh platform lain, jalankan
   `flutter create . --platforms=ios` (kode di `lib/` tidak ditimpa).
3. Uji rumus: `flutter test`
4. Buat APK: `flutter build apk`

## Catatan
- Database `pantau_bmi.db` sekarang versi 3 (tabel asupan). Data Tahap 1 tetap aman.
- Profil lama tanpa tanggal lahir masih berfungsi sebagai dewasa. Bila diubah lewat menu Profil, tanggal lahir wajib diisi.
- Data profil dan catatan tersimpan permanen di semua platform (SQLite di Android/iOS, penyimpanan lokal di web dan Windows).
- Pengaturan ringan (sudah melewati welcome, profil aktif) disimpan dengan shared preferences.
- Font Plus Jakarta Sans sudah disertakan di dalam aplikasi (folder `google_fonts/`, lisensi OFL).

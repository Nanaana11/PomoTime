# PomoTime

PomoTime adalah aplikasi mobile android untuk membantu mahasiswa mengatur sesi belajar dengan teknik Pomodoro dan mencatat statistik belajar harian dan mingguan.

## Dibuat Oleh

```
Nama    : I Gusti Agung Triana Putri
NIM     : 2401020001
Kelas   : Informatika / IF PAGI 1
Matkul  : Pemrograman Mobile
```

## Unduh APK

Silakan unduh file installer Android versi rilis terbaru melalui halaman [GitHub Releases](https://github.com/Nanaana11/PomoTime/releases) atau langsung klik tautan berikut:

- [Download APK PomoTime v1.0.0 (Ringan)](https://github.com/Nanaana11/PomoTime/releases/download/v1.0.0/app-arm64-v8a-release.apk)
- [Download APK PomoTime v1.0.0](https://github.com/Nanaana11/PomoTime/releases/download/v1.0.0/app-release.apk)

## Fitur

1. Daftar mata kuliah: tambah, lihat, ubah, dan hapus (CRUD).
2. Timer fokus dan istirahat: istirahat dimulai otomatis setelah sesi fokus selesai.
3. Riwayat sesi per mata kuliah: tanggal, jam, dan durasi setiap sesi fokus yang selesai.
4. Statistik: total menit hari ini dan minggu ini beserta grafik bar per hari.
5. Target menit harian yang bisa diubah dengan target minimal yaitu 25 menit.
6. Menghitung streak setiap kali memenuhi target harian.
7. Notifikasi lokal saat fokus atau istirahat selesai, walaupun aplikasi sedang berjalan di latar belakang.

## Cara menjalankan project

Kebutuhan: Flutter SDK dan HP Android (USB debugging aktif) atau emulator Android.

1. Unduh package:

   ```bash
   flutter pub get
   ```

2. Periksa kode dan jalankan unit test:

   ```bash
   flutter analyze
   flutter test
   ```

3. Jalankan aplikasi di HP atau emulator:

   ```bash
   flutter run
   ```

4. Membuat APK rilis:

   ```bash
   flutter build apk --release --split-per-abi
   ```

   Hasil build berada di `build/app/outputs/flutter-apk/`.

## Note

- Agar notifikasi selalu tepat waktu, atur baterai aplikasi PomoTime ke Tidak dibatasi / Tanpa batasan, terutama pada HP dengan penghemat baterai agresif (misalnya Xiaomi, OPPO, vivo, Samsung).
- Timer berjalan di dalam aplikasi. Jangan menutup aplikasi dari recent apps selama timer berjalan, agar sesi tetap tercatat.
- Aplikasi hanya untuk Android.

## Struktur Folder

```
lib/
├── main.dart
├── db/
│   └── database_helper.dart       # Akses SQLite (sqflite)
├── models/
│   ├── course.dart                # Model mata kuliah
│   └── session.dart               # Model sesi fokus
├── screens/
│   ├── history_screen.dart        # Riwayat sesi per mata kuliah
│   ├── home_screen.dart           # Daftar mata kuliah (CRUD)
│   ├── stats_screen.dart          # Statistik, target, dan streak
│   └── timer_screen.dart          # Timer fokus dan istirahat
├── services/
│   ├── app_provider.dart          # State data: mata kuliah, sesi, target
│   ├── notification_service.dart  # Notifikasi lokal
│   ├── pomodoro_service.dart      # Aturan bisnis, statistik, validasi (Dart murni)
│   └── timer_provider.dart        # State timer fokus/istirahat
└── widgets/
    ├── course_form_dialog.dart    # Form tambah/ubah mata kuliah
    └── state_views.dart           # Tampilan memuat, kosong, dan error
test/
└── pomodoro_test.dart             # Unit test aturan bisnis
```

## Screenshots Aplikasi

|                     Home                      |                     Timer                      |                     Riwayat                      |                   Statistik                    |
| :-------------------------------------------: | :--------------------------------------------: | :----------------------------------------------: | :--------------------------------------------: |
| <img src="screenshots/home.jpeg" width="220"> | <img src="screenshots/timer.jpeg" width="220"> | <img src="screenshots/riwayat.jpeg" width="220"> | <img src="screenshots/stats.jpeg" width="220"> |

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

# Tendik UAD Modern — Rebuild Komunitas

Flutter app dengan penyegaran UI berdasarkan inventaris statis APK `tendik.apk` yang diberikan pengguna. Proyek ini **bukan source asli aplikasi UAD** dan **bukan aplikasi resmi UAD**. Ini adalah implementasi ulang layar dan alur yang terlihat/teridentifikasi, dengan mode demo lokal.

> **Catatan file:** arsip ini berisi source project, bukan APK binary. APK release akan dihasilkan oleh GitHub Actions setelah project diunggah ke GitHub, atau dengan menjalankan build pada mesin yang memiliki Flutter dan Android SDK.

## Status yang penting diketahui

| Bagian | Status |
|---|---|
| Login / sesi | Mode demo lokal; field wajib diisi, tidak mengautentikasi ke UAD |
| Beranda dan navigasi | Berfungsi |
| Presensi masuk/pulang | Mengambil GPS dan menyimpan catatan di perangkat; bukan presensi resmi |
| Izin/cuti | Form dan riwayat tersimpan lokal |
| Agenda dan lembur | Form dan riwayat tersimpan lokal |
| Profil | Dapat diedit secara lokal |
| Monitoring/statistik | Dihitung dari catatan demo lokal |
| Shift, gaji, nilai, berita | Halaman contoh/placeholder; belum mengambil data server |
| Integrasi API UAD | Belum diaktifkan karena route, payload, dan aturan autentikasi lengkap tidak tersedia dari APK release |
| APK release | Dibangun melalui GitHub Actions atau mesin lokal yang memiliki Flutter + Android SDK |

**Jangan gunakan catatan presensi demo sebagai bukti kehadiran kerja.** Aplikasi ini tidak melakukan geofence, validasi lokasi kampus, verifikasi server, ataupun sinkronisasi ke sistem kepegawaian UAD.

## Teknologi

- Flutter stable **3.50.3** (Dart 3.14.3)
- Material 3
- `shared_preferences` untuk data demo lokal
- `geolocator` untuk membaca lokasi saat pengguna meminta presensi
- `intl` untuk format tanggal Bahasa Indonesia
- Android minimum API 24 pada rebuild ini

## Menjalankan di Windows

Pastikan Flutter stable 3.50.3 dan Android SDK/Android Studio sudah terpasang. Buka PowerShell pada folder proyek.

```powershell
flutter --version
flutter doctor
flutter pub get
powershell -ExecutionPolicy Bypass -File .\scripts\bootstrap_android.ps1
flutter run
```

Untuk Git Bash/WSL/Linux/macOS, gunakan `bash scripts/bootstrap_android.sh`. Kedua script bootstrap membuat folder Android dari Flutter SDK, lalu menambahkan permission jaringan/lokasi dan menetapkan `minSdk = 24`.

## Build APK release

```powershell
flutter pub get
powershell -ExecutionPolicy Bypass -File .\scripts\bootstrap_android.ps1
flutter analyze
flutter test
flutter build apk --release
```

APK akan berada di:

```text
build/app/outputs/flutter-apk/app-release.apk
```

APK yang dihasilkan adalah build baru dengan package ID `id.uad.tendikmodern`, sehingga tidak menimpa aplikasi asli yang memakai `bsi.uad.tendik`.

## Build APK lewat GitHub

1. Buat repository GitHub kosong.
2. Upload seluruh isi folder proyek ini ke branch `main`.
3. Buka tab **Actions** dan aktifkan workflow bila diminta.
4. Workflow **Build Android APK** berjalan saat push, pull request, atau `workflow_dispatch`.
5. Buka hasil run yang sukses, lalu unduh artifact `tendik-uad-modern-release`.

Workflow menggunakan Flutter 3.50.3, membuat Android scaffold, menjalankan analisis dan unit test, lalu membangun APK release.

## Login demo

Login tidak memeriksa akun UAD. Isi nama tampilan, username demo, dan password apa pun yang tidak kosong, lalu tekan **Masuk ke Mode Demo**. Password tidak disimpan. Data demo yang dicatat aplikasi akan tetap berada di perangkat setelah aplikasi ditutup.

## Struktur proyek

```text
lib/
  main.dart
  app_theme.dart
  models/records.dart
  services/app_store.dart
  services/location_service.dart
  services/uad_api_contract.dart
  screens/
    login_screen.dart
    home_shell.dart
    dashboard_screen.dart
    attendance_screen.dart
    activities_screen.dart
    feature_screen.dart
    profile_screen.dart
  widgets/ui_components.dart
assets/images/
.github/workflows/android-build.yml
scripts/bootstrap_android.sh
scripts/bootstrap_android.ps1
scripts/patch_android.py
docs/API-INTEGRATION.md
```

## Lisensi dan aset

Aset logo dan foto kampus di dalam `assets/images/` diekstrak dari APK yang diunggah pengguna untuk kebutuhan rekonstruksi tampilan. Pastikan Anda memiliki hak/izin untuk mendistribusikan kembali aset tersebut sebelum repository dibuat publik. Nama UAD dan logo digunakan sebagai identifikasi konteks; proyek ini tidak berafiliasi atau didukung secara resmi oleh Universitas Ahmad Dahlan.

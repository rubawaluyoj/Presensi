# Catatan Integrasi API UAD

Dokumen ini memisahkan fakta yang ditemukan dari APK release dengan hal yang belum diketahui. Jangan mengimplementasikan request produksi berdasarkan tebakan.

## Metadata statis yang ditemukan

- Base URL: `https://api.uad.ac.id:8443/index.php/g/Tendik/`
- Portal: `https://portal.uad.ac.id`
- Jalur avatar yang tertanam: `https://portal.uad.ac.id/avatar/`
- Nama operasi/simbol yang tertanam di binary: `login`, `fetchProfile`, `fetchPresensi`, `initPresensi`, `fetchShift`, `fetchGaji`, `fetchIzin`, `fetchNilai`, `listBerita`, `fetchLokasi`, `loadMonitoring`.
- Nama class/model yang terdeteksi mencakup `LoginService`, `ProfileApi`, `Presensi`, `Shift`, `Gaji`, `BeritaApi`, `MonitoringApi`, `NilaiApi`, `Absen`, dan `Profile`.

## Belum dapat dipastikan dari APK release

- HTTP method dan path lengkap tiap operasi.
- Parameter query/path dan bentuk JSON request.
- Bentuk respons dan aturan parsing lengkap.
- Mekanisme token/session, header otorisasi, refresh token, dan masa berlaku.
- Validasi lokasi/geofence dan payload presensi masuk/pulang.
- Aturan unggah lampiran untuk izin/cuti.
- Aturan akses role, monitoring, data gaji, nilai, dan berita.

## Syarat sebelum integrasi produksi

Dapatkan source Flutter asli atau dokumentasi API resmi/otorisasi dari pengelola sistem UAD. Setelah itu:

1. Definisikan DTO berdasarkan skema respons resmi.
2. Implementasikan login dan penyimpanan token menggunakan penyimpanan aman (bukan `shared_preferences`).
3. Cocokkan endpoint dengan method dan payload yang telah diverifikasi.
4. Terapkan validasi lokasi/permission sesuai kebijakan resmi.
5. Pisahkan environment development, staging, dan production.
6. Uji integrasi dengan akun uji, bukan akun pegawai produksi.
7. Jangan menulis token, password, NIP, koordinat, atau data gaji ke log.

`lib/services/uad_api_contract.dart` hanya menyimpan base URL dan nama operasi yang ditemukan. Tidak ada request jaringan yang dijalankan pada build ini.

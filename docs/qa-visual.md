# Daftar cek visual Somniva (sisi pengguna)

Tujuan: memenuhi aturan nomor 5, yaitu tampilan dicek di mode terang dan gelap, lebar HP dan lebar web, sebelum sebuah modul dianggap selesai.

Cara mengisi: ganti ☐ menjadi ☑ kalau halaman itu lolos. Kalau ada yang meleset, biarkan ☐, tulis singkat masalahnya di kolom catatan, dan kirim tangkapan layarnya ke Claude.

## Cara menjalankan

**Tampilan HP (di Chrome)**
1. Di `lib/main.dart`, ubah `lihatSebagaiAplikasi` menjadi `true`.
2. Jalankan `flutter run -d chrome`, tekan `F12`, aktifkan mode perangkat (ikon HP), pilih ukuran 390 x 844. Ulangi cek yang berisiko di ukuran sempit 360 x 800.
3. Mode gelap: Profil, Tampilan, pilih Gelap, Simpan tampilan.
4. Setelah selesai, kembalikan `lihatSebagaiAplikasi` ke `false`.

**Tampilan web**
1. Jalankan `flutter run -d chrome` dengan `lihatSebagaiAplikasi = false` dan jendela lebar (di atas 1100 piksel).
2. Mode gelap: tombol bulan di pojok, atau Profil, Tampilan.
3. Cek juga jendela sedang (sekitar 900 sampai 1000 piksel) pada halaman yang punya dua kolom.

Akun uji: `demo@somniva.test` / `rahasia123` (setelah `php artisan db:seed --class=JurnalContohSeeder`, hanya di lokal).

## Cek umum (berlaku di setiap halaman)

- Tidak ada teks terpotong, garis kuning-hitam overflow, atau elemen saling menimpa.
- Semua tombol terlihat sebagai tombol, termasuk di mode gelap (tidak menyatu dengan latar).
- Teks terbaca (kontras cukup) di terang dan gelap. Tidak ada warna cokelat atau amber yang hilang di mode gelap.
- Saat memuat tampil indikator loading. Saat server mati atau gagal tampil pesan jelas, bukan layar kosong.
- Tombol ikon punya tooltip atau label (arahkan kursor di web).
- Aksi yang menghapus atau tidak bisa dibatalkan meminta konfirmasi.
- Refresh halaman (`Ctrl+R`) tidak melempar pengguna ke tempat yang salah dan tidak menghilangkan data.

## Halaman HP

| Halaman | Terang | Gelap | Fokus cek | Catatan |
|---|---|---|---|---|
| Splash | ☐ | ☐ | Logo, cincin, orbit, huruf z, titik loading bergerak, pindah ke Onboarding sekitar 4,5 detik | |
| Onboarding (3 slide) | ☐ | ☐ | Lewati dan Mulai menuju Daftar, "Sudah punya akun? Masuk" menuju Login | |
| Login | ☐ | ☐ | Pesan galat terbaca di mode gelap, tombol lihat sandi, header melengkung | |
| Daftar | ☐ | ☐ | Kotak persetujuan dan pesannya terlihat di gelap, validasi tiap kolom | |
| Lupa sandi (dialog) | ☐ | ☐ | Alur kirim kode dan atur sandi baru | |
| Bar navigasi | ☐ | ☐ | Tab aktif lebih tegas dari lainnya, garis penanda berpindah, label tidak terpotong di 360 piksel | |
| Beranda | ☐ | ☐ | Kartu skor, kartu program, pintasan 2x2, ikon info | |
| Jurnal | ☐ | ☐ | Chip suasana 2x2, slider stres, kafein, aktivitas, gadget, pesan setelah simpan | |
| Analisis (Sleep Score) | ☐ | ☐ | Ring skor, grafik, ikon info istilah | |
| Sleep Debt | ☐ | ☐ | Angka, keterangan, tombol mulai program | |
| Pola & Korelasi | ☐ | ☐ | Lima kartu terisi (butuh minimal 2 catatan per kelompok), keadaan "analisis dimatikan" | |
| Program 14 Hari | ☐ | ☐ | Bar progres, centang hari, mulai ulang meminta konfirmasi | |
| Rekomendasi | ☐ | ☐ | Jam tidur, dasar rekomendasi, keadaan "rekomendasi pribadi dimatikan", tombol aktifkan pengingat | |
| Wind-down | ☐ | ☐ | Daftar rutinitas dan penghitung `0/4` | |
| Napas & relaksasi | ☐ | ☐ | Lingkaran napas bergerak, jeda dan lanjut | |
| Edukasi | ☐ | ☐ | Daftar dan chip kategori terlihat di gelap | |
| Ekspor PDF | ☐ | ☐ | Chip pilihan, tombol ekspor | |
| Profil | ☐ | ☐ | Data diri, simpan, keluar meminta konfirmasi | |
| Privasi data | ☐ | ☐ | Tiga saklar, konfirmasi matikan simpan riwayat, hapus riwayat, hapus akun dengan sandi | |
| Tampilan | ☐ | ☐ | Tiga pilihan tema jelas, bar progres sama dengan Beranda, simpan dan batal | |
| Pengingat | ☐ | ☐ | Jam tidur dan bangun, hari, simpan | |

## Halaman web

| Halaman | Terang | Gelap | Fokus cek | Catatan |
|---|---|---|---|---|
| Login | ☐ | ☐ | Dua panel, pesan galat, tombol lihat sandi | |
| Registrasi | ☐ | ☐ | Persetujuan dan validasi | |
| Dashboard | ☐ | ☐ | Kartu skor, grafik, pintasan, ikon info, sidebar | |
| Catat tidur (Jurnal) | ☐ | ☐ | Dua kolom di layar lebar (dua kartu sama tinggi), satu kolom di jendela sempit, tombol simpan di bawah kartu | |
| Sleep Score & Sleep Debt | ☐ | ☐ | Kartu dan grafik rapi | |
| Pola & Korelasi | ☐ | ☐ | Kartu berdampingan, keadaan "analisis dimatikan" | |
| Grafik & Riwayat | ☐ | ☐ | Chip rentang terlihat di gelap, riwayat | |
| Rekomendasi | ☐ | ☐ | Dasar rekomendasi, kalimat Sleep Debt | |
| Program 14 Hari | ☐ | ☐ | Bar progres, daftar hari | |
| Edukasi | ☐ | ☐ | Daftar dan filter | |
| Ekspor Laporan PDF | ☐ | ☐ | Pilihan rentang dan tombol | |
| Profil & Privasi | ☐ | ☐ | Saklar, hapus akun | |
| Tampilan | ☐ | ☐ | Tiga pilihan tema, simpan | |
| Pengingat | ☐ | ☐ | Simpan pengingat | |

## Uji alur (HP dan web)

- ☐ Daftar akun baru, lalu keluar, lalu masuk lagi.
- ☐ Catat jurnal, lihat Sleep Score, refresh halaman, catatan tetap ada.
- ☐ Matikan "Simpan riwayat tidur", catat jurnal, catatan tidak tersimpan, pesan jelas.
- ☐ Server dimatikan (`php artisan serve` dihentikan): halaman menampilkan pesan, bukan layar kosong.
- ☐ Token kedaluwarsa atau dihapus: kembali ke Login dengan pesan sesi berakhir.
- ☐ Tema tersimpan: pilih Gelap, simpan, tutup dan buka lagi aplikasi, tetap gelap.

## Ringkasan hasil (isi sebelum commit atau Pull Request)

- Tanggal uji:
- Jumlah halaman lolos / total:
- Masalah yang ditemukan dan sudah diperbaiki:
- Masalah yang ditunda (alasan):

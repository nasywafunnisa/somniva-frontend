import 'dart:async';
import 'package:flutter/foundation.dart';
import 'rekomendasi.dart';
import 'servis_auth.dart';
import 'servis_notifikasi.dart';

/// Pengaturan Pengingat Jadwal Tidur, tersimpan di server (per akun).
/// Selama belum pernah disimpan, dipakai jadwal bawaan hasil rekomendasi.
/// Setiap perubahan yang berhasil disimpan juga dipasang sebagai notifikasi
/// terjadwal di HP lewat [ServisNotifikasi].
class StorePengingat extends ChangeNotifier {
  StorePengingat._();
  static final StorePengingat instance = StorePengingat._();

  int _tidur = Rekomendasi.tidurMenit; // menit sejak 00:00
  int _bangun = Rekomendasi.bangunMenit;
  bool _windDownAktif = true;
  bool _tidurAktif = true;
  bool _alarmAktif = true;
  HasilJadwal _hasilJadwal = HasilJadwal.berhasil;

  /// Senin sampai Minggu. Awalnya Senin-Jumat aktif.
  final List<bool> _hari = [true, true, true, true, true, false, false];

  int get tidurMenit => _tidur;
  int get bangunMenit => _bangun;
  bool get windDownAktif => _windDownAktif;
  bool get tidurAktif => _tidurAktif;
  bool get alarmAktif => _alarmAktif;
  List<bool> get hari => List<bool>.of(_hari);

  /// Hasil penjadwalan notifikasi pada simpan terakhir.
  HasilJadwal get hasilJadwal => _hasilJadwal;

  /// Wind-down dimulai sekian menit sebelum jam tidur.
  int get windDownMenit => Rekomendasi.windDown(_tidur);

  JadwalPengingat _jadwal() {
    return JadwalPengingat(
      tidurMenit: _tidur,
      bangunMenit: _bangun,
      windDownMenit: windDownMenit,
      windDown: _windDownAktif,
      tidur: _tidurAktif,
      alarm: _alarmAktif,
      hari: hari,
    );
  }

  /// Mengisi nilai dari jawaban server.
  void _terapkan(Map d) {
    final t = d['tidur_menit'];
    final b = d['bangun_menit'];
    if (t is num) _tidur = t.toInt();
    if (b is num) _bangun = b.toInt();
    _windDownAktif = d['wind_down'] != false;
    _tidurAktif = d['pengingat_tidur'] != false;
    _alarmAktif = d['alarm'] != false;
    final h = d['hari'];
    if (h is List) {
      for (var i = 0; i < _hari.length && i < h.length; i++) {
        _hari[i] = h[i] == true;
      }
    }
    notifyListeners();
  }

  /// Ambil pengaturan tersimpan. Kalau belum ada atau gagal dimuat,
  /// jadwal bawaan dipertahankan dan notifikasi di HP tidak diubah
  /// (supaya gangguan koneksi tidak menghapus pengingat yang sudah ada).
  /// Kalau berhasil, jadwal di HP dipasang ulang tanpa meminta izin.
  Future<void> muat() async {
    try {
      final r = await ServisAuth.instance.panggilAuth('GET', '/pengingat');
      final d = r['data'];
      if (d is Map) {
        _terapkan(d);
        _hasilJadwal = await ServisNotifikasi.instance
            .jadwalkan(_jadwal(), mintaIzin: false);
      }
    } on GalatAuth {
      // Tidak fatal: pengingat memakai jadwal bawaan.
    }
  }

  /// Simpan ke server lalu pasang notifikasinya di HP. null = berhasil
  /// tersimpan, selain itu pesan galat (nilai di aplikasi tidak berubah kalau
  /// gagal). Hasil pemasangan notifikasi dibaca lewat [hasilJadwal].
  Future<String?> simpan({
    required int tidur,
    required int bangun,
    required bool windDown,
    required bool pengingatTidur,
    required bool alarm,
    required List<bool> hari,
  }) async {
    try {
      final r = await ServisAuth.instance.panggilAuth(
        'PUT',
        '/pengingat',
        isi: {
          'tidur_menit': tidur,
          'bangun_menit': bangun,
          'wind_down': windDown,
          'pengingat_tidur': pengingatTidur,
          'alarm': alarm,
          'hari': hari,
        },
      );
      final d = r['data'];
      if (d is Map) _terapkan(d);
      _hasilJadwal = await ServisNotifikasi.instance.jadwalkan(_jadwal());
      return null;
    } on GalatAuth catch (e) {
      return e.pesan;
    }
  }

  /// Dipakai tombol "Aktifkan pengingat" di halaman Rekomendasi.
  /// null = berhasil, selain itu pesan galat.
  Future<String?> aktifkanDariRekomendasi(int tidur) {
    return simpan(
      tidur: tidur,
      bangun: _bangun,
      windDown: true,
      pengingatTidur: true,
      alarm: _alarmAktif,
      hari: hari,
    );
  }

  /// Kembali ke jadwal bawaan dan menghapus notifikasi di HP
  /// (dipakai saat keluar atau hapus akun).
  void bersihkan() {
    _tidur = Rekomendasi.tidurMenit;
    _bangun = Rekomendasi.bangunMenit;
    _windDownAktif = true;
    _tidurAktif = true;
    _alarmAktif = true;
    _hasilJadwal = HasilJadwal.berhasil;
    const bawaan = [true, true, true, true, true, false, false];
    for (var i = 0; i < _hari.length; i++) {
      _hari[i] = bawaan[i];
    }
    unawaited(ServisNotifikasi.instance.batalkanSemua());
    notifyListeners();
  }
}

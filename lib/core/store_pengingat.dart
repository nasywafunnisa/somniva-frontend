import 'package:flutter/foundation.dart';
import 'rekomendasi.dart';
import 'servis_auth.dart';

/// Pengaturan Pengingat Jadwal Tidur, tersimpan di server (per akun).
/// Selama belum pernah disimpan, dipakai jadwal bawaan hasil rekomendasi.
/// Notifikasi sungguhan di HP dibuat di tahap berikutnya.
class StorePengingat extends ChangeNotifier {
  StorePengingat._();
  static final StorePengingat instance = StorePengingat._();

  int _tidur = Rekomendasi.tidurMenit; // menit sejak 00:00
  int _bangun = Rekomendasi.bangunMenit;
  bool _windDownAktif = true;
  bool _tidurAktif = true;
  bool _alarmAktif = true;

  /// Senin sampai Minggu. Awalnya Senin-Jumat aktif.
  final List<bool> _hari = [true, true, true, true, true, false, false];

  int get tidurMenit => _tidur;
  int get bangunMenit => _bangun;
  bool get windDownAktif => _windDownAktif;
  bool get tidurAktif => _tidurAktif;
  bool get alarmAktif => _alarmAktif;
  List<bool> get hari => List<bool>.of(_hari);

  /// Wind-down dimulai sekian menit sebelum jam tidur.
  int get windDownMenit => Rekomendasi.windDown(_tidur);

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
  /// jadwal bawaan dipertahankan.
  Future<void> muat() async {
    try {
      final r = await ServisAuth.instance.panggilAuth('GET', '/pengingat');
      final d = r['data'];
      if (d is Map) _terapkan(d);
    } on GalatAuth {
      // Tidak fatal: pengingat memakai jadwal bawaan.
    }
  }

  /// Simpan ke server. null = berhasil, selain itu pesan galat
  /// (nilai di aplikasi tidak berubah kalau gagal).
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

  /// Kembali ke jadwal bawaan (dipakai saat keluar atau hapus akun).
  void bersihkan() {
    _tidur = Rekomendasi.tidurMenit;
    _bangun = Rekomendasi.bangunMenit;
    _windDownAktif = true;
    _tidurAktif = true;
    _alarmAktif = true;
    const bawaan = [true, true, true, true, true, false, false];
    for (var i = 0; i < _hari.length; i++) {
      _hari[i] = bawaan[i];
    }
    notifyListeners();
  }
}

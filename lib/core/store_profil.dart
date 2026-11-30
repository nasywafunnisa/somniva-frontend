import 'package:flutter/foundation.dart';
import 'servis_auth.dart';

/// Data profil dan izin privasi pengguna yang sedang masuk.
/// Disimpan di server (API Laravel) dan dimuat lagi setiap kali masuk.
class StoreProfil extends ChangeNotifier {
  StoreProfil._();
  static final StoreProfil instance = StoreProfil._();

  static const String _namaAwal = 'Sari Wulandari';
  static const String _emailAwal = 'sari@email.com';
  static const int _bangunAwal = 6 * 60 + 30; // 06:30
  static const int _targetAwal = 8;

  String _nama = _namaAwal;
  String _email = _emailAwal;
  int _bangunMenit = _bangunAwal;
  int _targetJam = _targetAwal;

  bool _simpanRiwayat = true;
  bool _analisisKorelasi = true;
  bool _rekomendasiPribadi = true;

  String get nama => _nama;
  String get email => _email;
  int get bangunMenit => _bangunMenit;
  int get targetJam => _targetJam;

  bool get simpanRiwayat => _simpanRiwayat;
  bool get analisisKorelasi => _analisisKorelasi;
  bool get rekomendasiPribadi => _rekomendasiPribadi;

  /// Nama depan (kata pertama) untuk sapaan.
  String get namaDepan {
    final bagian = _nama.trim().split(RegExp(r'\s+'));
    return bagian.first.isEmpty ? 'Kamu' : bagian.first;
  }

  /// Huruf pertama untuk lingkaran avatar.
  String get inisial => namaDepan.substring(0, 1).toUpperCase();

  void simpanProfil({
    String? nama,
    String? email,
    int? bangunMenit,
    int? targetJam,
  }) {
    if (nama != null && nama.trim().isNotEmpty) _nama = nama.trim();
    if (email != null && email.trim().isNotEmpty) _email = email.trim();
    if (bangunMenit != null) _bangunMenit = bangunMenit;
    if (targetJam != null) _targetJam = targetJam;
    notifyListeners();
  }

  static String _jam(int menit) =>
      '${(menit ~/ 60).toString().padLeft(2, '0')}:${(menit % 60).toString().padLeft(2, '0')}';

  /// Simpan perubahan profil ke server. null = berhasil, selain itu pesan galat.
  Future<String?> simpanKeServer({
    required String nama,
    required String email,
    required int bangunMenit,
    required int targetJam,
  }) async {
    try {
      final d = await ServisAuth.instance.panggilAuth('PUT', '/profil', isi: {
        'nama': nama.trim(),
        'email': email.trim(),
        'target_tidur_jam': targetJam,
        'jam_bangun': _jam(bangunMenit),
      });
      // Pakai data dari server kalau ada, supaya tampilan sama dengan database.
      final p = d['pengguna'];
      if (p is Map) {
        final jam = '${p['jam_bangun'] ?? ''}'.split(':');
        int? menit;
        if (jam.length >= 2) {
          final j = int.tryParse(jam[0]);
          final m = int.tryParse(jam[1]);
          if (j != null && m != null) menit = j * 60 + m;
        }
        simpanProfil(
          nama: p['nama']?.toString() ?? nama,
          email: p['email']?.toString() ?? email,
          bangunMenit: menit ?? bangunMenit,
          targetJam: p['target_tidur_jam'] is int
              ? p['target_tidur_jam'] as int
              : targetJam,
        );
      } else {
        simpanProfil(
          nama: nama,
          email: email,
          bangunMenit: bangunMenit,
          targetJam: targetJam,
        );
      }
      return null;
    } on GalatAuth catch (e) {
      return e.pesan;
    }
  }

  /// Ambil 3 izin privasi dari server.
  Future<void> muatIzin() async {
    try {
      final d = await ServisAuth.instance.panggilAuth('GET', '/privasi');
      final x = d['data'];
      if (x is Map) {
        _simpanRiwayat = x['simpan_riwayat'] != false;
        _analisisKorelasi = x['analisis_korelasi'] != false;
        _rekomendasiPribadi = x['rekomendasi_pribadi'] != false;
        notifyListeners();
      }
    } on GalatAuth {
      // Biarkan nilai bawaan; akan dicoba lagi saat masuk berikutnya.
    }
  }

  /// Ubah izin: tampil langsung, lalu dikirim ke server. Kalau gagal,
  /// nilainya dikembalikan. null = berhasil, selain itu pesan galat.
  Future<String?> ubahIzin({
    bool? simpanRiwayat,
    bool? analisisKorelasi,
    bool? rekomendasiPribadi,
  }) async {
    final lama = [_simpanRiwayat, _analisisKorelasi, _rekomendasiPribadi];
    _simpanRiwayat = simpanRiwayat ?? _simpanRiwayat;
    _analisisKorelasi = analisisKorelasi ?? _analisisKorelasi;
    _rekomendasiPribadi = rekomendasiPribadi ?? _rekomendasiPribadi;
    notifyListeners();
    try {
      await ServisAuth.instance.panggilAuth('PUT', '/privasi', isi: {
        if (simpanRiwayat != null) 'simpan_riwayat': simpanRiwayat,
        if (analisisKorelasi != null) 'analisis_korelasi': analisisKorelasi,
        if (rekomendasiPribadi != null)
          'rekomendasi_pribadi': rekomendasiPribadi,
      });
      return null;
    } on GalatAuth catch (e) {
      _simpanRiwayat = lama[0];
      _analisisKorelasi = lama[1];
      _rekomendasiPribadi = lama[2];
      notifyListeners();
      return e.pesan;
    }
  }

  /// Dipakai saat keluar / akun dihapus: kembali ke data awal (hanya di aplikasi).
  void reset() {
    _nama = _namaAwal;
    _email = _emailAwal;
    _bangunMenit = _bangunAwal;
    _targetJam = _targetAwal;
    _simpanRiwayat = true;
    _analisisKorelasi = true;
    _rekomendasiPribadi = true;
    notifyListeners();
  }
}

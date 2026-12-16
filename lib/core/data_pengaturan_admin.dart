import 'dart:convert';
import 'package:flutter/material.dart';
import 'api_admin.dart';

/// Satu baris catatan perubahan pengaturan.
class CatatanPengaturan {
  final String teks;
  final DateTime waktu;
  const CatatanPengaturan(this.teks, this.waktu);

  String get jam =>
      '${waktu.hour.toString().padLeft(2, '0')}:${waktu.minute.toString().padLeft(2, '0')}';
}

/// Pengaturan sistem admin, tersimpan di database lewat API.
class StorePengaturanAdmin extends ChangeNotifier {
  StorePengaturanAdmin._();
  static final StorePengaturanAdmin instance = StorePengaturanAdmin._();

  bool _pendaftaranBuka = true;
  bool _notifikasiEmail = true;
  bool _pemeliharaan = false;
  List<CatatanPengaturan> _catatan = [];

  bool get pendaftaranBuka => _pendaftaranBuka;
  bool get notifikasiEmail => _notifikasiEmail;
  bool get pemeliharaan => _pemeliharaan;

  /// Catatan terbaru di urutan pertama.
  List<CatatanPengaturan> get catatan => List.unmodifiable(_catatan);

  void _terapkan(Map<String, dynamic> j) {
    _pendaftaranBuka = j['pendaftaran_buka'] as bool;
    _notifikasiEmail = j['notifikasi_email'] as bool;
    _pemeliharaan = j['pemeliharaan'] as bool;
    _catatan = [
      for (final c in (j['catatan'] as List))
        CatatanPengaturan(
          c['teks'] as String,
          DateTime.parse(c['waktu'] as String).toLocal(),
        ),
    ];
    notifyListeners();
  }

  Future<void> muat() async {
    try {
      final res = await ApiAdmin.get('/admin/pengaturan');
      if (res.statusCode != 200) return;
      _terapkan(jsonDecode(res.body) as Map<String, dynamic>);
    } catch (_) {}
  }

  /// true = tersimpan di server.
  Future<bool> _simpan(Map<String, dynamic> isi) async {
    try {
      final res = await ApiAdmin.kirim('PATCH', '/admin/pengaturan', isi);
      if (res.statusCode == 200) {
        _terapkan(jsonDecode(res.body) as Map<String, dynamic>);
        return true;
      }
    } catch (_) {}
    return false;
  }

  Future<bool> ubahPendaftaran(bool nilai) async {
    final lama = _pendaftaranBuka;
    _pendaftaranBuka = nilai;
    notifyListeners();
    final ok = await _simpan({'pendaftaran_buka': nilai});
    if (!ok) {
      _pendaftaranBuka = lama;
      notifyListeners();
    }
    return ok;
  }

  Future<bool> ubahNotifikasi(bool nilai) async {
    final lama = _notifikasiEmail;
    _notifikasiEmail = nilai;
    notifyListeners();
    final ok = await _simpan({'notifikasi_email': nilai});
    if (!ok) {
      _notifikasiEmail = lama;
      notifyListeners();
    }
    return ok;
  }

  Future<bool> ubahPemeliharaan(bool nilai) async {
    final lama = _pemeliharaan;
    _pemeliharaan = nilai;
    notifyListeners();
    final ok = await _simpan({'pemeliharaan': nilai});
    if (!ok) {
      _pemeliharaan = lama;
      notifyListeners();
    }
    return ok;
  }
}
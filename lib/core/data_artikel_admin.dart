import 'dart:convert';
import 'package:flutter/material.dart';
import 'api_admin.dart';

/// Satu artikel di Manajemen Artikel & Edukasi.
class ArtikelKelola {
  final int id;
  final String judul;
  final String kategori;
  final String isi;
  final bool terbit; // false = draf

  const ArtikelKelola({
    required this.id,
    required this.judul,
    required this.kategori,
    required this.isi,
    required this.terbit,
  });

  ArtikelKelola salinDengan({
    String? judul,
    String? kategori,
    String? isi,
    bool? terbit,
  }) =>
      ArtikelKelola(
        id: id,
        judul: judul ?? this.judul,
        kategori: kategori ?? this.kategori,
        isi: isi ?? this.isi,
        terbit: terbit ?? this.terbit,
      );
}

/// Daftar artikel untuk halaman admin, diambil dari API.
class StoreArtikelAdmin extends ChangeNotifier {
  StoreArtikelAdmin._();
  static final StoreArtikelAdmin instance = StoreArtikelAdmin._();

  static const List<String> kategori = [
    'Kebiasaan',
    'Kafein',
    'Kamar',
    'Relaksasi',
  ];

  int _idSementara = 1000000;
  List<ArtikelKelola> _daftar = [];

  List<ArtikelKelola> get semua => List.unmodifiable(_daftar);
  int get jumlahTerbit => _daftar.where((a) => a.terbit).length;
  int get jumlahDraf => _daftar.length - jumlahTerbit;

  Future<void> muat() async {
    try {
      final res = await ApiAdmin.get('/admin/artikel');
      if (res.statusCode != 200) return;
      final data = jsonDecode(res.body) as List;
      _daftar = data
          .map((j) => ArtikelKelola(
                id: j['id'] as int,
                judul: j['judul'] as String,
                kategori: j['kategori'] as String,
                isi: j['isi'] as String,
                terbit: j['terbit'] as bool,
              ))
          .toList();
      notifyListeners();
    } catch (_) {}
  }

  List<ArtikelKelola> cari({String status = 'Semua'}) {
    return _daftar.where((a) {
      if (status == 'Terbit') return a.terbit;
      if (status == 'Draf') return !a.terbit;
      return true;
    }).toList();
  }

  ArtikelKelola? ambil(int id) {
    final i = _daftar.indexWhere((a) => a.id == id);
    return i < 0 ? null : _daftar[i];
  }

  ArtikelKelola simpan({
    int? id,
    required String judul,
    required String kategoriArtikel,
    required String isi,
    required bool terbit,
  }) {
    final i = id == null ? -1 : _daftar.indexWhere((a) => a.id == id);
    final ArtikelKelola hasil;
    if (i >= 0) {
      _daftar[i] = _daftar[i].salinDengan(
        judul: judul,
        kategori: kategoriArtikel,
        isi: isi,
        terbit: terbit,
      );
      hasil = _daftar[i];
    } else {
      hasil = ArtikelKelola(
        id: _idSementara++,
        judul: judul,
        kategori: kategoriArtikel,
        isi: isi,
        terbit: terbit,
      );
      _daftar.insert(0, hasil);
    }
    notifyListeners();
    _kirimSimpan(i >= 0 ? id : null, judul, kategoriArtikel, isi, terbit);
    return hasil;
  }

  Future<void> _kirimSimpan(int? id, String judul, String kategoriArtikel,
      String isi, bool terbit) async {
    try {
      await ApiAdmin.kirim(
        id == null ? 'POST' : 'PUT',
        id == null ? '/admin/artikel' : '/admin/artikel/$id',
        {
          'judul': judul,
          'kategori': kategoriArtikel,
          'isi': isi,
          'terbit': terbit,
        },
      );
    } catch (_) {}
    await muat();
  }

  void hapus(int id) {
    _daftar.removeWhere((a) => a.id == id);
    notifyListeners();
    _kirimHapus(id);
  }

  Future<void> _kirimHapus(int id) async {
    try {
      await ApiAdmin.kirim('DELETE', '/admin/artikel/$id');
    } catch (_) {}
    await muat();
  }
}
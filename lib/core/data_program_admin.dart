import 'package:flutter/material.dart';
import 'dart:convert';
import 'api_admin.dart';

enum StatusProgram { aktif, draf, nonaktif }

extension StatusProgramTeks on StatusProgram {
  String get label {
    switch (this) {
      case StatusProgram.aktif:
        return 'Aktif';
      case StatusProgram.draf:
        return 'Draf';
      case StatusProgram.nonaktif:
        return 'Nonaktif';
    }
  }
}

/// Satu tugas harian dalam sebuah program.
class TugasProgram {
  final int hari;
  final String teks;
  const TugasProgram(this.hari, this.teks);
}

/// Satu program di Manajemen Program (data CONTOH).
class ProgramKelola {
  final int id;
  final String nama;
  final StatusProgram status;
  final int peserta;
  final List<TugasProgram> tugas;

  const ProgramKelola({
    required this.id,
    required this.nama,
    required this.status,
    required this.peserta,
    required this.tugas,
  });

  ProgramKelola salinDengan({
    String? nama,
    StatusProgram? status,
    List<TugasProgram>? tugas,
  }) =>
      ProgramKelola(
        id: id,
        nama: nama ?? this.nama,
        status: status ?? this.status,
        peserta: peserta,
        tugas: tugas ?? this.tugas,
      );
}

/// Daftar program untuk halaman admin. Perubahan hanya tersimpan selama
/// aplikasi terbuka (hilang kalau halaman di-refresh).
/// Nanti diganti data asli dari database.
class StoreProgramAdmin extends ChangeNotifier {
  StoreProgramAdmin._();
  static final StoreProgramAdmin instance = StoreProgramAdmin._();

  static const int maksTugas = 30;

  List<ProgramKelola> _daftar = [];

  List<ProgramKelola> get semua => List.unmodifiable(_daftar);

  static ProgramKelola _dariJson(Map<String, dynamic> j) => ProgramKelola(
        id: j['id'] as int,
        nama: j['nama'] as String,
        status: StatusProgram.values.firstWhere(
          (s) => s.name == j['status'],
          orElse: () => StatusProgram.draf,
        ),
        peserta: j['peserta'] as int,
        tugas: [
          for (final t in j['tugas'] as List)
            TugasProgram(t['hari'] as int, t['teks'] as String),
        ],
      );

  Future<void> muat() async {
    try {
      final res = await ApiAdmin.get('/admin/program');
      if (res.statusCode != 200) return;
      final data = jsonDecode(res.body) as List;
      _daftar =
          data.map((j) => _dariJson(j as Map<String, dynamic>)).toList();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _kirim(String metode, String path,
      [Map<String, dynamic>? isi]) async {
    try {
      await ApiAdmin.kirim(metode, path, isi);
    } catch (_) {}
    await muat();
  }

  ProgramKelola? ambil(int id) {
    final i = _daftar.indexWhere((p) => p.id == id);
    return i < 0 ? null : _daftar[i];
  }

  int _cari(int id) => _daftar.indexWhere((p) => p.id == id);

  /// Program baru berstatus Draf. Null kalau gagal dibuat di server.
  Future<ProgramKelola?> buat(String nama) async {
    try {
      final res =
          await ApiAdmin.kirim('POST', '/admin/program', {'nama': nama});
      if (res.statusCode != 201) return null;
      final baru = _dariJson(jsonDecode(res.body) as Map<String, dynamic>);
      _daftar.insert(0, baru);
      notifyListeners();
      return baru;
    } catch (_) {
      return null;
    }
  }

  void ubahNama(int id, String nama) {
    final i = _cari(id);
    if (i < 0) return;
    _daftar[i] = _daftar[i].salinDengan(nama: nama);
    notifyListeners();
    _kirim('PATCH', '/admin/program/$id', {'nama': nama});
  }

  void ubahStatus(int id, StatusProgram status) {
    final i = _cari(id);
    if (i < 0) return;
    _daftar[i] = _daftar[i].salinDengan(status: status);
    notifyListeners();
    _kirim('PATCH', '/admin/program/$id', {'status': status.name});
  }

  void hapus(int id) {
    _daftar.removeWhere((p) => p.id == id);
    notifyListeners();
    _kirim('DELETE', '/admin/program/$id');
  }

  void tambahTugas(int id, String teks) {
    final i = _cari(id);
    if (i < 0 || _daftar[i].tugas.length >= maksTugas) return;
    final lama = _daftar[i].tugas;
    _daftar[i] = _daftar[i]
        .salinDengan(tugas: [...lama, TugasProgram(lama.length + 1, teks)]);
    notifyListeners();
    _kirim('POST', '/admin/program/$id/tugas', {'teks': teks});
  }

  void ubahTugas(int id, int hari, String teks) {
    final i = _cari(id);
    if (i < 0) return;
    _daftar[i] = _daftar[i].salinDengan(tugas: [
      for (final t in _daftar[i].tugas)
        t.hari == hari ? TugasProgram(t.hari, teks) : t,
    ]);
    notifyListeners();
    _kirim('PUT', '/admin/program/$id/tugas/$hari', {'teks': teks});
  }

  /// Menghapus tugas, lalu nomor hari sesudahnya digeser naik.
  void hapusTugas(int id, int hari) {
    final i = _cari(id);
    if (i < 0) return;
    final sisa = [
      for (final t in _daftar[i].tugas)
        if (t.hari != hari) t,
    ];
    _daftar[i] = _daftar[i].salinDengan(tugas: [
      for (var n = 0; n < sisa.length; n++) TugasProgram(n + 1, sisa[n].teks),
    ]);
    notifyListeners();
    _kirim('DELETE', '/admin/program/$id/tugas/$hari');
  }
}

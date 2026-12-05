import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pilihan tampilan: Terang, Gelap, atau mengikuti pengaturan perangkat.
enum PilihanTema { terang, gelap, sistem }

/// Pengaturan tampilan (terang/gelap/sistem).
/// Disimpan di perangkat lewat shared_preferences, bukan di server: tema
/// adalah preferensi per perangkat dan harus sudah benar sejak layar pertama,
/// sebelum pengguna masuk. Bawaan untuk perangkat baru: mengikuti sistem.
class StoreTema extends ChangeNotifier {
  StoreTema._();
  static final StoreTema instance = StoreTema._();

  static const String _kunciPilihan = 'tema_pilihan';

  // Yang sedang tampil (bisa berupa pratinjau di halaman Tampilan).
  PilihanTema _pilihan = PilihanTema.sistem;

  // Yang sudah disimpan.
  PilihanTema _pilihanTersimpan = PilihanTema.sistem;

  bool _gelapTerakhir = false;

  PilihanTema get pilihan => _pilihan;

  /// Membaca pilihan tersimpan dari perangkat. Dipanggil sekali di main()
  /// sebelum runApp. Kalau penyimpanan tidak bisa dibaca (mode privat, data
  /// dibersihkan), tampilan memakai bawaan: mengikuti sistem.
  Future<void> muat() async {
    try {
      final p = await SharedPreferences.getInstance();
      final nama = p.getString(_kunciPilihan);
      _pilihan = PilihanTema.values.firstWhere(
        (e) => e.name == nama,
        orElse: () => PilihanTema.sistem,
      );
    } catch (_) {
      // Dibiarkan memakai bawaan.
    }
    _pilihanTersimpan = _pilihan;
    notifyListeners();
  }

  /// Menulis pilihan ke perangkat. Kegagalan menulis tidak mengganggu
  /// tampilan yang sedang berjalan.
  Future<void> _tulis() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(_kunciPilihan, _pilihanTersimpan.name);
    } catch (_) {
      // Pilihan tetap berlaku sampai aplikasi ditutup.
    }
  }

  /// Apakah sekarang harus tampil gelap. [perangkat] adalah kecerahan
  /// yang dipakai sistem, dipakai saat pilihannya "Sistem".
  bool gelapSekarang(Brightness perangkat) {
    final hasil = switch (_pilihan) {
      PilihanTema.terang => false,
      PilihanTema.gelap => true,
      PilihanTema.sistem => perangkat == Brightness.dark,
    };
    _gelapTerakhir = hasil;
    return hasil;
  }

  /// Menampilkan pilihan langsung (belum disimpan).
  void pratinjau({required PilihanTema pilihan}) {
    _pilihan = pilihan;
    notifyListeners();
  }

  /// "Simpan tampilan": menjadikan pilihan sekarang permanen di perangkat.
  void simpan() {
    _pilihanTersimpan = _pilihan;
    _tulis();
  }

  /// Keluar dari halaman Tampilan tanpa menyimpan: kembali ke yang tersimpan.
  void batalkan() {
    if (_pilihan == _pilihanTersimpan) {
      return;
    }
    _pilihan = _pilihanTersimpan;
    notifyListeners();
  }

  /// Tombol bulan di web: bolak-balik Terang <-> Gelap, langsung disimpan.
  void balik() {
    _pilihan = _gelapTerakhir ? PilihanTema.terang : PilihanTema.gelap;
    simpan();
    notifyListeners();
  }
}

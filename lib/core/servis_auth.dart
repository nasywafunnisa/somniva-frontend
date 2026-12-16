import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'store_profil.dart';
import 'store_program.dart';
import 'store_tidur.dart';
import 'store_pengingat.dart';

/// Kesalahan dari server atau jaringan, dengan pesan yang siap ditampilkan.
class GalatAuth implements Exception {
  final String pesan;
  final int? status;
  GalatAuth(this.pesan, [this.status]);

  @override
  String toString() => pesan;
}

/// Layanan autentikasi: memanggil API Laravel (somniva-api).
/// Daftar, masuk, keluar, dan lupa kata sandi (kode 6 digit).
class ServisAuth {
  ServisAuth._();
  static final ServisAuth instance = ServisAuth._();

  static const String _kunciToken = 'token_somniva';

  /// Alamat server bisa diganti saat menjalankan aplikasi:
  /// flutter run --dart-define=API_URL=http://192.168.1.5:8000/api
  static const String _dariLingkungan = String.fromEnvironment('API_URL');

  /// Web/Windows: 127.0.0.1. Emulator Android: 10.0.2.2 (alamat laptop).
  static String get alamat {
    if (_dariLingkungan.isNotEmpty) return _dariLingkungan;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api';
    }
    return 'http://127.0.0.1:8000/api';
  }

  String? _token;

  /// Bertambah satu setiap kali sesi login diakhiri server (token ditolak,
  /// kedaluwarsa, atau dicabut). main.dart mendengarkannya untuk mengembalikan
  /// pengguna ke halaman Masuk.
  final ValueNotifier<int> sesiBerakhir = ValueNotifier<int>(0);

  bool get sudahMasuk => _token != null;

  Future<String?> _ambilToken() async {
    if (_token != null) return _token;
    try {
      final p = await SharedPreferences.getInstance();
      _token = p.getString(_kunciToken);
    } catch (_) {}
    return _token;
  }

  Future<void> _simpanToken(String? token) async {
    _token = token;
    try {
      final p = await SharedPreferences.getInstance();
      if (token == null) {
        await p.remove(_kunciToken);
      } else {
        await p.setString(_kunciToken, token);
      }
    } catch (_) {}
  }

  // ---------------------------------------------------------------------
  // Dasar: kirim permintaan dan baca jawaban
  // ---------------------------------------------------------------------

  Future<http.Response> _kirim(
    String jalur, {
    Map<String, dynamic>? isi,
    bool denganToken = false,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    if (denganToken) {
      final t = await _ambilToken();
      if (t != null) headers['Authorization'] = 'Bearer $t';
    }
    try {
      return await http
          .post(
            Uri.parse('$alamat$jalur'),
            headers: headers,
            body: jsonEncode(isi ?? <String, dynamic>{}),
          )
          .timeout(const Duration(seconds: 12));
    } on TimeoutException {
      throw GalatAuth('Server terlalu lama menjawab. Coba lagi sebentar.');
    } catch (_) {
      throw GalatAuth(
        'Tidak bisa terhubung ke server. Pastikan server menyala '
        '(php artisan serve) dan alamatnya benar.',
      );
    }
  }

  Map<String, dynamic> _json(http.Response r) {
    try {
      final d = jsonDecode(r.body);
      return d is Map<String, dynamic> ? d : <String, dynamic>{};
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  /// Menyusun pesan galat dari jawaban server (validasi 422, dll).
  GalatAuth _galat(http.Response r) {
    if (r.statusCode == 429) {
      return GalatAuth(
          'Terlalu sering mencoba. Tunggu sebentar lalu coba lagi.', 429);
    }
    final d = _json(r);
    final errors = d['errors'];
    if (errors is Map && errors.isNotEmpty) {
      final pertama = errors.values.first;
      if (pertama is List && pertama.isNotEmpty) {
        return GalatAuth(_indonesia(pertama.first.toString()), r.statusCode);
      }
    }
    final pesan = d['message'];
    if (pesan is String && pesan.isNotEmpty && r.statusCode < 500) {
      return GalatAuth(_indonesia(pesan), r.statusCode);
    }
    return GalatAuth(
      'Server sedang bermasalah (kode ${r.statusCode}). Coba lagi nanti.',
      r.statusCode,
    );
  }

  /// Menerjemahkan beberapa pesan bawaan Laravel yang paling sering muncul.
  String _indonesia(String p) {
    final t = p.toLowerCase();
    if (t.contains('already been taken')) {
      return 'Email ini sudah dipakai akun lain.';
    }
    if (t.contains('valid email')) return 'Format email belum benar.';
    if (t.contains('unauthenticated')) {
      return 'Sesi berakhir. Silakan masuk lagi.';
    }
    return p;
  }

  int? _angka(dynamic v) => v is int ? v : int.tryParse('$v');

  /// "06:30:00" atau "06:30" menjadi menit sejak tengah malam.
  int? _menit(dynamic v) {
    if (v is! String) return null;
    final bagian = v.split(':');
    if (bagian.length < 2) return null;
    final j = int.tryParse(bagian[0]);
    final m = int.tryParse(bagian[1]);
    if (j == null || m == null) return null;
    return j * 60 + m;
  }

  /// Simpan token dan isi data profil dari jawaban daftar/masuk.
  Future<void> _mulaiSesi(Map<String, dynamic> d) async {
    final t = d['token'];
    if (t is String && t.isNotEmpty) await _simpanToken(t);
    final p = d['pengguna'];
    if (p is Map) {
      StoreProfil.instance.simpanProfil(
        nama: p['nama']?.toString(),
        email: p['email']?.toString(),
        targetJam: _angka(p['target_tidur_jam']),
        bangunMenit: _menit(p['jam_bangun']),
      );
    }
    StoreTidur.instance.bersihkan();
    StoreTidur.instance.muat();
    StoreProfil.instance.muatIzin();
    StoreProgram.instance.bersihkan();
    StorePengingat.instance.bersihkan();
    StoreProgram.instance.muat();
    StorePengingat.instance.muat();
  }

  // ---------------------------------------------------------------------
  // Permintaan yang butuh login (jurnal, dll)
  // ---------------------------------------------------------------------

  /// Dipanggil saat server menolak token (401). Menghapus token dan data
  /// lokal, lalu memberi tahu aplikasi supaya kembali ke halaman Masuk.
  /// Beberapa permintaan yang gagal bersamaan hanya memicu satu pemberitahuan.
  Future<void> _akhiriSesi() async {
    final adaSesi = _token != null;
    await _simpanToken(null);
    StoreTidur.instance.bersihkan();
    StoreProfil.instance.reset();
    StoreProgram.instance.bersihkan();
    StorePengingat.instance.bersihkan();
    if (adaSesi) sesiBerakhir.value++;
  }

  /// Kirim permintaan dengan token. [metode]: GET, POST, PUT, atau DELETE.
  /// Mengembalikan isi JSON. Melempar [GalatAuth] kalau gagal.
  Future<Map<String, dynamic>> panggilAuth(
    String metode,
    String jalur, {
    Map<String, dynamic>? isi,
  }) async {
    final t = await _ambilToken();
    if (t == null) {
      throw GalatAuth('Kamu belum masuk. Silakan masuk dulu.', 401);
    }
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $t',
    };
    final uri = Uri.parse('$alamat$jalur');
    late http.Response r;
    try {
      final Future<http.Response> permintaan;
      if (metode == 'GET') {
        permintaan = http.get(uri, headers: headers);
      } else if (metode == 'DELETE') {
        permintaan = http.delete(uri,
            headers: headers, body: isi == null ? null : jsonEncode(isi));
      } else if (metode == 'PUT') {
        permintaan = http.put(uri,
            headers: headers, body: jsonEncode(isi ?? <String, dynamic>{}));
      } else {
        permintaan = http.post(uri,
            headers: headers, body: jsonEncode(isi ?? <String, dynamic>{}));
      }
      r = await permintaan.timeout(const Duration(seconds: 12));
    } on TimeoutException {
      throw GalatAuth('Server terlalu lama menjawab. Coba lagi sebentar.');
    } catch (_) {
      throw GalatAuth(
        'Tidak bisa terhubung ke server. Pastikan server menyala '
        'dan kamu tersambung ke internet.',
      );
    }
    if (r.statusCode == 401) {
      await _akhiriSesi();
      throw GalatAuth('Sesimu berakhir. Silakan masuk lagi.', 401);
    }
    if (r.statusCode < 200 || r.statusCode >= 300) throw _galat(r);
    return _json(r);
  }

  // ---------------------------------------------------------------------
  // Pulihkan sesi (dipakai saat aplikasi dibuka / halaman di-refresh)
  // ---------------------------------------------------------------------

  /// true = masih ada sesi yang sah, data profil sudah diisi ulang.
  /// Token ditolak server (401) = token dihapus. Server tidak terjangkau =
  /// token dibiarkan, tapi pengguna diminta masuk lagi.
  Future<bool> pulihkanSesi() async {
    final t = await _ambilToken();
    if (t == null) return false;
    try {
      final r = await http.get(
        Uri.parse('$alamat/me'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $t',
        },
      ).timeout(const Duration(seconds: 8));
      if (r.statusCode == 200) {
        final d = _json(r);
        final p = d['pengguna'] is Map ? d['pengguna'] : d;
        if (p is Map) {
          StoreProfil.instance.simpanProfil(
            nama: p['nama']?.toString(),
            email: p['email']?.toString(),
            targetJam: _angka(p['target_tidur_jam']),
            bangunMenit: _menit(p['jam_bangun']),
          );
        }
        StoreTidur.instance.muat();
        StoreProfil.instance.muatIzin();
        StoreProgram.instance.muat();
        StorePengingat.instance.muat();
        return true;
      }
      if (r.statusCode == 401) await _simpanToken(null);
      return false;
    } catch (_) {
      return false;
    }
  }

  // ---------------------------------------------------------------------
  // Daftar, masuk, keluar
  // ---------------------------------------------------------------------

  Future<void> daftar({
    required String nama,
    required String email,
    required String sandi,
    required int targetJam,
  }) async {
    final r = await _kirim('/register', isi: {
      'nama': nama,
      'email': email,
      'password': sandi,
      'target_tidur_jam': targetJam,
    });
    if (r.statusCode != 200 && r.statusCode != 201) throw _galat(r);
    await _mulaiSesi(_json(r));
  }

  Future<void> masuk(String email, String sandi) async {
    final r = await _kirim('/login', isi: {
      'email': email,
      'password': sandi,
    });
    if (r.statusCode != 200) throw _galat(r);
    await _mulaiSesi(_json(r));
  }

  /// Keluar: token dicabut di server, lalu dihapus dari perangkat.
  /// Walaupun server tidak terjangkau, pengguna tetap keluar dari aplikasi.
  Future<void> keluar() async {
    try {
      await _kirim('/logout', denganToken: true);
    } catch (_) {}
    await _simpanToken(null);
    StoreTidur.instance.bersihkan();
    StoreProfil.instance.reset();
    StoreProgram.instance.bersihkan();
    StorePengingat.instance.bersihkan();
  }

  /// Hapus akun beserta semua datanya di server. Server meminta [sandi]
  /// untuk memastikan yang menghapus adalah pemilik akun.
  /// null = berhasil, selain itu pesan galat.
  Future<String?> hapusAkun(String sandi) async {
    try {
      await panggilAuth('DELETE', '/akun', isi: {'password': sandi});
    } on GalatAuth catch (e) {
      return e.pesan;
    }
    await _simpanToken(null);
    StoreTidur.instance.bersihkan();
    StoreProfil.instance.reset();
    StoreProgram.instance.bersihkan();
    StorePengingat.instance.bersihkan();
    return null;
  }

  /// Mengganti kata sandi akun yang sedang masuk. Server memeriksa [lama]
  /// dan mencabut sesi di perangkat lain; sesi di perangkat ini tetap berlaku.
  /// null = berhasil, selain itu pesan galat.
  Future<String?> gantiSandi({
    required String lama,
    required String baru,
    required String konfirmasi,
  }) async {
    try {
      await panggilAuth('PUT', '/akun/sandi', isi: {
        'password_lama': lama,
        'password_baru': baru,
        'password_baru_confirmation': konfirmasi,
      });
      return null;
    } on GalatAuth catch (e) {
      return e.pesan;
    }
  }

  // ---------------------------------------------------------------------
  // Lupa kata sandi
  // ---------------------------------------------------------------------

  /// Meminta kode 6 digit. Di server mode pengembangan, jawabannya memuat
  /// "kode_uji" (karena email belum dikirim sungguhan), dikembalikan di sini.
  Future<String?> kirimKodeReset(String email) async {
    final r = await _kirim('/lupa-sandi', isi: {'email': email.trim()});
    if (r.statusCode != 200) throw _galat(r);
    final kode = _json(r)['kode_uji'];
    return kode?.toString();
  }

  /// Mengecek kode 6 digit. true = benar, false = salah/kedaluwarsa.
  Future<bool> cekKode(String email, String kode) async {
    final r = await _kirim('/cek-kode', isi: {
      'email': email.trim(),
      'kode': kode.trim(),
    });
    if (r.statusCode == 200) return true;
    if (r.statusCode == 422) return false;
    throw _galat(r);
  }

  /// Mengganti kata sandi memakai kode yang sudah benar.
  Future<void> aturSandiBaru(String email, String kode, String sandi) async {
    final r = await _kirim('/reset-sandi', isi: {
      'email': email.trim(),
      'kode': kode.trim(),
      'password': sandi,
    });
    if (r.statusCode != 200) throw _galat(r);
  }
}

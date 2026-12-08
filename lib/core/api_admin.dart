import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';

/// Pintu tunggal komunikasi aplikasi admin dengan API: menyimpan token sesi,
/// menambahkan header, dan menangani sesi yang berakhir.
class ApiAdmin {
  ApiAdmin._();

  /// Token sesi admin; null = belum masuk.
  static String? token;

  /// Dipanggil sekali saat server menolak token (kedaluwarsa atau dicabut).
  static void Function()? onSesiHabis;

  static Map<String, String> get _header => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  static Uri _uri(String path) => Uri.parse('${ApiConfig.baseUrl}$path');

  static Future<http.Response> get(String path) async =>
      _periksa(await http.get(_uri(path), headers: _header));

  static Future<http.Response> kirim(String metode, String path,
      [Map<String, dynamic>? isi]) async {
    final req = http.Request(metode, _uri(path))..headers.addAll(_header);
    if (isi != null) req.body = jsonEncode(isi);
    return _periksa(await http.Response.fromStream(await req.send()));
  }

  /// Kalau server menjawab 401 saat kita membawa token, sesi dianggap habis.
  static http.Response _periksa(http.Response res) {
    if (res.statusCode == 401 && token != null) {
      token = null;
      onSesiHabis?.call();
    }
    return res;
  }

  /// null = berhasil, selain itu pesan galat.
  static Future<String?> masuk(String email, String sandi) async {
    try {
      final res = await kirim(
          'POST', '/login', {'email': email.trim(), 'password': sandi});
      if (res.statusCode == 429) {
        return 'Terlalu banyak percobaan. Tunggu sebentar lalu coba lagi.';
      }
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      if (res.statusCode != 200) {
        return (data['message'] ?? 'Email atau kata sandi admin salah.')
            .toString();
      }
      token = data['token'] as String?;
      if (data['pengguna']?['peran'] != 'admin') {
        // Akun biasa tidak boleh memegang sesi di sini: cabut tokennya di server.
        await keluar();
        return 'Akun ini bukan akun admin.';
      }
      return null;
    } catch (_) {
      return 'Tidak dapat terhubung ke server.';
    }
  }

  /// Mengakhiri sesi: mencabut token di server, lalu menghapusnya dari aplikasi.
  static Future<void> keluar() async {
    if (token == null) return;
    try {
      await http.post(_uri('/logout'), headers: _header);
    } catch (_) {}
    token = null;
  }
}
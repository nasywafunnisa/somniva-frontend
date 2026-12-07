import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';

class ApiAdmin {
  ApiAdmin._();

  static String? token;

  static Map<String, String> get _header => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  static Uri _uri(String path) => Uri.parse('${ApiConfig.baseUrl}$path');

  static Future<http.Response> get(String path) =>
      http.get(_uri(path), headers: _header);

  static Future<http.Response> kirim(String metode, String path,
      [Map<String, dynamic>? isi]) async {
    final req = http.Request(metode, _uri(path))..headers.addAll(_header);
    if (isi != null) req.body = jsonEncode(isi);
    return http.Response.fromStream(await req.send());
  }

  /// null = berhasil, selain itu pesan galat.
  static Future<String?> masuk(String email, String sandi) async {
    try {
      final res = await kirim(
          'POST', '/login', {'email': email.trim(), 'password': sandi});
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      if (res.statusCode != 200) {
        return (data['message'] ?? 'Email atau kata sandi admin salah.')
            .toString();
      }
      if (data['pengguna']?['peran'] != 'admin') {
        return 'Akun ini bukan akun admin.';
      }
      token = data['token'] as String?;
      return null;
    } catch (_) {
      return 'Tidak dapat terhubung ke server.';
    }
  }
}
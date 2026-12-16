/// Aturan pengecekan isian formulir. Dipakai Login, Registrasi, Lupa sandi,
/// dan Ganti kata sandi.
class Validator {
  Validator._();

  /// Panjang minimal kata sandi yang dibuat. Harus sama dengan aturan di
  /// server (DaftarRequest, reset sandi, dan GantiSandiRequest).
  static const int minSandi = 8;

  static String? nama(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'Nama wajib diisi';
    if (t.length < 2) return 'Nama terlalu pendek';
    return null;
  }

  static String? email(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'Email wajib diisi';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(t)) {
      return 'Format email belum benar';
    }
    return null;
  }

  /// Kata sandi yang DIBUAT (daftar, lupa sandi, ganti sandi): minimal [minSandi].
  static String? sandi(String? v) {
    final t = v ?? '';
    if (t.isEmpty) return 'Kata sandi wajib diisi';
    if (t.length < minSandi) return 'Minimal $minSandi karakter';
    return null;
  }

  /// Kata sandi saat MASUK: hanya harus diisi. Panjangnya sengaja tidak
  /// diperiksa supaya akun lama dengan sandi pendek tetap bisa masuk; benar
  /// atau salahnya dinilai server.
  static String? sandiMasuk(String? v) {
    if ((v ?? '').isEmpty) return 'Kata sandi wajib diisi';
    return null;
  }
}

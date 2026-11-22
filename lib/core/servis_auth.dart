/// Layanan autentikasi SEMENTARA (simulasi, belum ada server).
///
/// Semua fungsi di sini hanya berjalan di dalam aplikasi dan hilang kalau
/// halaman di-refresh. Nanti, di tahap database, isi fungsi-fungsi ini diganti
/// pemanggilan ke PHP + MySQL (kirim email berisi kode, cek kode, simpan kata
/// sandi ter-hash, dan verifikasi token Google). Tampilannya tidak perlu diubah.
class ServisAuth {
  ServisAuth._();
  static final ServisAuth instance = ServisAuth._();

  /// Kode verifikasi contoh. Belum ada email sungguhan yang dikirim.
  static const String kodeContoh = '123456';

  /// Kata sandi baru hasil "Lupa kata sandi", per email (huruf kecil).
  final Map<String, String> _sandiBaru = {};

  String _kunci(String email) => email.trim().toLowerCase();

  /// Meminta kode reset. Sementara hanya menunggu sebentar.
  Future<void> kirimKodeReset(String email) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
  }

  /// Mengecek kode 6 digit.
  Future<bool> cekKode(String email, String kode) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return kode.trim() == kodeContoh;
  }

  /// Menyimpan kata sandi baru untuk [email].
  Future<void> aturSandiBaru(String email, String sandi) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    _sandiBaru[_kunci(email)] = sandi;
  }

  /// Dipakai saat Masuk. Email yang belum pernah mengganti kata sandi tetap
  /// diterima seperti sebelumnya (login sementara). Email yang sudah
  /// mengganti kata sandi harus memakai kata sandi barunya.
  bool sandiCocok(String email, String sandi) {
    final tersimpan = _sandiBaru[_kunci(email)];
    return tersimpan == null || tersimpan == sandi;
  }

  /// Masuk dengan Google (SIMULASI). Nanti: login Google sungguhan lalu
  /// verifikasi token di server.
  Future<void> masukGoogle(String email) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
  }
}

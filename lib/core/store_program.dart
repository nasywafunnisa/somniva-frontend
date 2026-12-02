import 'package:flutter/material.dart';
import 'servis_auth.dart';

/// Rencana satu hari dalam Program 14 Hari.
class RencanaHari {
  final String judul;
  final List<String> tugas; // selalu 3 tugas
  const RencanaHari(this.judul, this.tugas);
}

/// Status Program 14 Hari: hari ke berapa, dan tugas mana yang sudah dicentang.
/// Disimpan di server (API Laravel) per pengguna.
class StoreProgram extends ChangeNotifier {
  StoreProgram._();
  static final StoreProgram instance = StoreProgram._();

  static const int total = 14;

  /// Isi program. Langkah-langkah umum kebersihan tidur (sleep hygiene),
  /// disusun sendiri sebagai bahan edukasi, bukan terapi medis.
  static const List<RencanaHari> rencana = [
    RencanaHari('Kenali kebiasaanmu', [
      'Catat jam tidur dan bangun di jurnal',
      'Catat jumlah kafein hari ini',
      'Tentukan jam bangun yang bisa kamu pertahankan',
    ]),
    RencanaHari('Jam bangun tetap', [
      'Bangun di jam yang sama dengan kemarin',
      'Cari cahaya pagi selama 10 menit',
      'Catat suasana hatimu di jurnal',
    ]),
    RencanaHari('Kafein lebih awal', [
      'Hentikan kafein setelah 15:00',
      'Minum air putih cukup di sore hari',
      'Catat tidurmu di jurnal',
    ]),
    RencanaHari('Jeda sebelum tidur', [
      'Redupkan lampu 30 menit sebelum tidur',
      'Siapkan kamar yang sejuk, gelap, dan tenang',
      'Catat tidurmu di jurnal',
    ]),
    RencanaHari('Rutinitas tenang', [
      'Matikan layar 45 menit sebelum tidur',
      'Latihan napas 4–7–8 selama 5 menit',
      'Tidur sebelum 22:30',
    ]),
    RencanaHari('Gerak ringan', [
      'Jalan kaki atau peregangan 20–30 menit',
      'Selesaikan makan malam 2–3 jam sebelum tidur',
      'Matikan layar 45 menit sebelum tidur',
    ]),
    RencanaHari('Tinjau minggu pertama', [
      'Lihat Sleep Score 7 harimu',
      'Pilih satu kebiasaan yang paling terasa membantu',
      'Tidur sebelum 22:30',
    ]),
    RencanaHari('Jadwal akhir pekan', [
      'Bangun paling lambat 1 jam dari jam biasa',
      'Batasi tidur siang maksimal 30 menit',
      'Catat tidurmu di jurnal',
    ]),
    RencanaHari('Ringankan pikiran', [
      'Tulis 3 hal yang masih kamu pikirkan',
      'Latihan napas 4–7–8 selama 5 menit',
      'Matikan layar 45 menit sebelum tidur',
    ]),
    RencanaHari('Kamar yang nyaman', [
      'Kurangi cahaya dan suara di kamar',
      'Pakai tempat tidur hanya untuk tidur',
      'Tidur sebelum 22:30',
    ]),
    RencanaHari('Peregangan malam', [
      'Peregangan ringan selama 5 menit',
      'Relaksasi otot selama 5 menit',
      'Matikan layar 45 menit sebelum tidur',
    ]),
    RencanaHari('Konsisten tanpa kafein sore', [
      'Tanpa kafein setelah 15:00',
      'Bangun di jam yang sama',
      'Tidur sebelum 22:30',
    ]),
    RencanaHari('Pertahankan', [
      'Ulangi rutinitas tenang malam ini',
      'Latihan napas 4–7–8 selama 5 menit',
      'Catat tidurmu di jurnal',
    ]),
    RencanaHari('Tinjau hasilmu', [
      'Bandingkan Sleep Score awal dan sekarang',
      'Tulis kebiasaan yang ingin kamu lanjutkan',
      'Tentukan jam tidur dan bangun tetapmu',
    ]),
  ];

  static DateTime _hariIni() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  /// Tanggal mulai program. Sebelum data dari server tiba: hari ini (Hari 1).
  DateTime _mulai = _hariIni();

  /// Tugas yang sudah dicentang: nomor hari -> nomor tugas (0 sampai 2).
  Map<int, Set<int>> _centang = {};

  static String _tanggalTeks(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Pakai isi "data" dari jawaban server.
  void _terapkan(dynamic data) {
    if (data is! Map) return;
    final t = DateTime.tryParse('${data['mulai']}');
    if (t != null) _mulai = DateTime(t.year, t.month, t.day);
    final baru = <int, Set<int>>{};
    final c = data['centang'];
    if (c is Map) {
      c.forEach((k, v) {
        final hari = int.tryParse('$k');
        if (hari == null || v is! List) return;
        final set = <int>{};
        for (final x in v) {
          final n = x is int ? x : int.tryParse('$x');
          if (n != null && n >= 0 && n <= 2) set.add(n);
        }
        if (set.isNotEmpty) baru[hari] = set;
      });
    }
    _centang = baru;
  }

  /// Ambil status program dari server.
  Future<void> muat() async {
    try {
      final d = await ServisAuth.instance.panggilAuth('GET', '/program');
      _terapkan(d['data']);
      notifyListeners();
    } on GalatAuth {
      // Biarkan tampilan awal (Hari 1); dicoba lagi saat masuk berikutnya.
    }
  }

  /// Kosongkan data di aplikasi saja (dipakai saat keluar / ganti akun).
  void bersihkan() {
    _mulai = _hariIni();
    _centang = {};
    notifyListeners();
  }

  /// Hari program hari ini (1 sampai 14), mengikuti tanggal.
  int get hariAktif {
    final selisih = _hariIni().difference(_mulai).inDays;
    return (selisih + 1).clamp(1, total);
  }

  String get judulHariIni => rencana[hariAktif - 1].judul;

  bool dicentang(int hari, int tugas) =>
      _centang[hari]?.contains(tugas) ?? false;

  bool selesai(int hari) => (_centang[hari]?.length ?? 0) == 3;

  int get jumlahSelesai =>
      List.generate(total, (i) => i + 1).where(selesai).length;

  /// Persen berdasarkan hari berjalan (Hari 5 dari 14 = 36%).
  int get persen => (hariAktif / total * 100).round();

  /// Hanya tugas di hari ini yang bisa dicentang. Tampil langsung, lalu
  /// dikirim ke server; kalau gagal, dikembalikan.
  /// null = berhasil, selain itu pesan galat.
  Future<String?> ubahCentang(int hari, int tugas) async {
    if (hari != hariAktif) return null;
    final set = _centang.putIfAbsent(hari, () => <int>{});
    final sebelumnya = set.contains(tugas);
    if (sebelumnya) {
      set.remove(tugas);
    } else {
      set.add(tugas);
    }
    notifyListeners();
    try {
      await ServisAuth.instance.panggilAuth('PUT', '/program/centang', isi: {
        'hari': hari,
        'tugas': tugas,
        'dicentang': !sebelumnya,
      });
      return null;
    } on GalatAuth catch (e) {
      final s2 = _centang.putIfAbsent(hari, () => <int>{});
      if (sebelumnya) {
        s2.add(tugas);
      } else {
        s2.remove(tugas);
      }
      notifyListeners();
      return e.pesan;
    }
  }

  /// Mulai program dari Hari 1 lagi (semua centang dihapus).
  /// null = berhasil, selain itu pesan galat.
  Future<String?> mulaiUlang() async {
    try {
      final d = await ServisAuth.instance.panggilAuth(
        'POST',
        '/program/mulai',
        isi: {'tanggal': _tanggalTeks(_hariIni())},
      );
      _terapkan(d['data']);
      notifyListeners();
      return null;
    } on GalatAuth catch (e) {
      return e.pesan;
    }
  }

  /// KHUSUS DEMO: maju satu hari supaya hari berikutnya bisa diperlihatkan.
  /// Hanya berjalan di server mode lokal. null = berhasil.
  Future<String?> majuSatuHariDemo() async {
    if (hariAktif >= total) return null;
    try {
      final d =
          await ServisAuth.instance.panggilAuth('POST', '/program/maju-demo');
      _terapkan(d['data']);
      notifyListeners();
      return null;
    } on GalatAuth catch (e) {
      return e.pesan;
    }
  }
}

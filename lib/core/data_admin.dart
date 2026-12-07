import 'package:flutter/material.dart';
import 'dart:convert';
import 'api_admin.dart';

/// Akun dan pengaturan admin.
/// Sementara belum ada server: akun admin berupa akun contoh.
/// Nanti diganti pengecekan ke PHP + MySQL (tahap database).
class StoreAdmin extends ChangeNotifier {
  StoreAdmin._();
  static final StoreAdmin instance = StoreAdmin._();

  /// Akun contoh untuk masuk (sesuai desain Login Admin).
  static const String emailContoh = 'admin@somniva.id';
  static const String sandiContoh = 'admin12345';

  String _nama = 'Admin Somniva';
  String _email = emailContoh;
  String _sandi = sandiContoh;

  String get nama => _nama;
  String get email => _email;

  String get inisial {
    final t = _nama.trim();
    return t.isEmpty ? 'A' : t.substring(0, 1).toUpperCase();
  }

  /// Simpan profil admin. [sandiBaru] kosong = kata sandi tidak diubah.
  /// Sementara hanya tersimpan selama aplikasi terbuka.
  void simpanProfil({
    required String nama,
    required String email,
    String sandiBaru = '',
  }) {
    _nama = nama.trim();
    _email = email.trim();
    if (sandiBaru.isNotEmpty) _sandi = sandiBaru;
    notifyListeners();
  }

  /// Benar kalau email dan kata sandi cocok dengan akun admin.
  bool cekMasuk(String email, String sandi) {
    return email.trim().toLowerCase() == _email.toLowerCase() &&
        sandi == _sandi;
  }
}

/// Satu baris di daftar "Artikel terpopuler".
class ArtikelPopuler {
  final String judul;
  final String kategori;
  final int baca;
  const ArtikelPopuler(this.judul, this.kategori, this.baca);
}

/// Satu baris di kartu "Penyelesaian Program 14 Hari".
class PenyelesaianProgram {
  final String label;
  final int persen;
  const PenyelesaianProgram(this.label, this.persen);
}

/// Data CONTOH untuk Dashboard Admin (data agregat saja, bukan data pribadi).
/// Nanti diganti data asli dari database.
class DataAdmin {
  DataAdmin._();

  static const int totalPengguna = 12480;
  static const int penggunaBaruBulanIni = 642;
  static const int aktif7Hari = 8214;
  static const int artikelTerbit = 48;
  static const int artikelDraf = 3;
  static const int pesertaProgram = 1516;
  static const String programTerbanyak = 'Program 14 Hari';

  /// Persen pengguna aktif 7 hari dari total.
  static int get persenAktif => (aktif7Hari * 100 / totalPengguna).round();

  /// Pendaftar baru 7 hari terakhir, dari yang terlama ke hari ini.
  static const List<int> pendaftar7Hari = [78, 92, 85, 110, 96, 122, 102];

  /// Nama hari untuk 7 hari terakhir, berakhir di hari ini.
  static List<String> get labelHari7 {
    const nama = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    final sekarang = DateTime.now();
    return List<String>.generate(7, (i) {
      final hari = sekarang.subtract(Duration(days: 6 - i));
      return nama[hari.weekday - 1];
    });
  }

  static const List<PenyelesaianProgram> penyelesaian = [
    PenyelesaianProgram('Selesai', 41),
    PenyelesaianProgram('Sedang berjalan', 38),
    PenyelesaianProgram('Berhenti', 21),
  ];

  static const List<ArtikelPopuler> artikelPopuler = [
    ArtikelPopuler(
        'Mengapa jam tidur yang konsisten penting', 'Kebiasaan', 1842),
    ArtikelPopuler('Kafein dan tidur: kapan batas terbaik?', 'Kafein', 1316),
    ArtikelPopuler('Menyiapkan kamar yang nyaman untuk tidur', 'Kamar', 974),
  ];

  /// 2026-10-12 -> "12 Okt 2026"
  static String tanggalPendek(DateTime d) {
    const bulan = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', //
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    return '${d.day} ${bulan[d.month - 1]} ${d.year}';
  }

  /// 0 -> "Hari ini", 1 -> "Kemarin", 5 -> "5 hari lalu"
  static String terakhirMasuk(int hariLalu) {
    if (hariLalu <= 0) return 'Hari ini';
    if (hariLalu == 1) return 'Kemarin';
    return '$hariLalu hari lalu';
  }

  /// 12480 -> "12.480"
  static String ribuan(int n) {
    final s = n.toString();
    final b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
      b.write(s[i]);
    }
    return b.toString();
  }
}

/// Satu akun pengguna di Manajemen Pengguna.
/// Hanya data akun. Tidak ada jurnal, catatan, atau skor tidur pribadi.
class AkunPengguna {
  final int id;
  final String nama;
  final String email;
  final DateTime daftar;
  final int hariLaluMasuk;
  final bool aktif;

  const AkunPengguna({
    required this.id,
    required this.nama,
    required this.email,
    required this.daftar,
    required this.hariLaluMasuk,
    required this.aktif,
  });

  String get inisial =>
      nama.trim().isEmpty ? '?' : nama.trim().substring(0, 1).toUpperCase();

  AkunPengguna salinDengan({bool? aktif}) => AkunPengguna(
        id: id,
        nama: nama,
        email: email,
        daftar: daftar,
        hariLaluMasuk: hariLaluMasuk,
        aktif: aktif ?? this.aktif,
      );
}

/// Daftar akun untuk halaman Manajemen Pengguna (data CONTOH).
/// Perubahan status hanya tersimpan selama aplikasi terbuka.
/// Nanti diganti data asli dari database.
class StorePenggunaAdmin extends ChangeNotifier {
  StorePenggunaAdmin._();
  static final StorePenggunaAdmin instance = StorePenggunaAdmin._();

  List<AkunPengguna> _daftar = [];
  int total = 0;

  Future<void> muat() async {
    try {
      final res = await ApiAdmin.get('/admin/pengguna');
      if (res.statusCode != 200) return;
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      final data = body['data'] as List;
      total = body['total'] as int? ?? data.length;
      _daftar = data.map((j) {
        final daftar = DateTime.parse(j['daftar'] as String);
        final terakhir = j['terakhir_masuk'] != null
            ? DateTime.parse(j['terakhir_masuk'] as String)
            : daftar;
        return AkunPengguna(
          id: j['id'] as int,
          nama: j['nama'] as String,
          email: j['email'] as String,
          daftar: daftar,
          hariLaluMasuk: DateTime.now().difference(terakhir).inDays,
          aktif: j['aktif'] as bool,
        );
      }).toList();
      notifyListeners();
    } catch (_) {}
  }

  List<AkunPengguna> get semua => List.unmodifiable(_daftar);

  /// [status]: 'Semua', 'Aktif', atau 'Nonaktif'.
  /// [kata]: dicocokkan ke nama atau email (huruf besar/kecil tidak berpengaruh).
  List<AkunPengguna> cari({String status = 'Semua', String kata = ''}) {
    final k = kata.trim().toLowerCase();
    return _daftar.where((a) {
      if (status == 'Aktif' && !a.aktif) return false;
      if (status == 'Nonaktif' && a.aktif) return false;
      if (k.isEmpty) return true;
      return a.nama.toLowerCase().contains(k) ||
          a.email.toLowerCase().contains(k);
    }).toList();
  }

  void ubahStatus(int id, bool aktif) {
    final i = _daftar.indexWhere((a) => a.id == id);
    if (i < 0) return;
    _daftar[i] = _daftar[i].salinDengan(aktif: aktif);
    notifyListeners();
    _kirimStatus(id, aktif);
  }

  Future<void> _kirimStatus(int id, bool aktif) async {
    try {
      final r = await ApiAdmin.kirim(
          'PATCH', '/admin/pengguna/$id/status', {'aktif': aktif});
      if (r.statusCode != 200) await muat();
    } catch (_) {
      await muat();
    }
  }
}

/// Statistik Dashboard dari API (/admin/statistik).
class StoreStatistikAdmin extends ChangeNotifier {
  StoreStatistikAdmin._();
  static final StoreStatistikAdmin instance = StoreStatistikAdmin._();

  int totalPengguna = 0;
  int penggunaBaruBulanIni = 0;
  int aktif7Hari = 0;
  int artikelTerbit = 0;
  int artikelDraf = 0;
  int pesertaProgram = 0;
  String? programTerbanyak;
  List<int> pendaftar7Hari = List<int>.filled(7, 0);
  List<String> labelHari7 = DataAdmin.labelHari7;
  List<ArtikelPopuler> artikelPopuler = [];

  int get persenAktif =>
      totalPengguna == 0 ? 0 : (aktif7Hari * 100 / totalPengguna).round();

  Future<void> muat() async {
    try {
      final res = await ApiAdmin.get('/admin/statistik');
      if (res.statusCode != 200) return;
      final j = jsonDecode(res.body) as Map<String, dynamic>;
      const nama = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
      final hari = (j['pendaftar_7_hari'] as List).cast<Map<String, dynamic>>();

      totalPengguna = j['total_pengguna'] as int;
      penggunaBaruBulanIni = j['pengguna_baru_bulan_ini'] as int;
      aktif7Hari = j['aktif_7_hari'] as int;
      artikelTerbit = j['artikel_terbit'] as int;
      artikelDraf = j['artikel_draf'] as int;
      pesertaProgram = j['peserta_program'] as int;
      programTerbanyak = j['program_terbanyak'] as String?;
      pendaftar7Hari = [for (final h in hari) h['jumlah'] as int];
      labelHari7 = [
        for (final h in hari)
          nama[DateTime.parse(h['tanggal'] as String).weekday - 1],
      ];
      artikelPopuler = [
        for (final a in (j['artikel_populer'] as List))
          ArtikelPopuler(a['judul'] as String, a['kategori'] as String,
              a['dibaca'] as int),
      ];
      notifyListeners();
    } catch (_) {}
  }
}

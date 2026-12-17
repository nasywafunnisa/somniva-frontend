import 'package:flutter/material.dart';
import 'data_contoh.dart';
import 'entri_tidur.dart';
import 'servis_auth.dart';

/// Satu catatan jurnal pada satu tanggal.
class CatatanTidur {
  /// Hanya tanggalnya (jam 00:00).
  final DateTime tanggal;
  final EntriTidur entri;
  const CatatanTidur(this.tanggal, this.entri);
}

/// Catatan jurnal tidur milik pengguna yang sedang masuk.
/// Datanya dimuat dari server (API Laravel) dan disimpan ke sana.
/// Pengguna baru belum punya catatan: [kosong] bernilai true.
class StoreTidur extends ChangeNotifier {
  StoreTidur._();
  static final StoreTidur instance = StoreTidur._();

  /// Nilai awal formulir jurnal (BUKAN data pengguna).
  static const EntriTidur _awal = EntriTidur(
    tidur: TimeOfDay(hour: 23, minute: 0),
    bangun: TimeOfDay(hour: 6, minute: 15),
    suasana: 'Tenang',
    stres: 3,
    kafein: 2,
    kafeinTerakhir: TimeOfDay(hour: 15, minute: 30),
    aktif: true,
    gadgetMenit: 100,
  );

  List<CatatanTidur> _catatan = [];
  bool _memuat = false;
  String? _galatMuat;
  bool _terakhirTersimpan = true;

  // ---------------------------------------------------------------------
  // Status
  // ---------------------------------------------------------------------

  /// true kalau pengguna belum punya satu pun catatan.
  bool get kosong => _catatan.isEmpty;

  /// true selama catatan sedang diambil dari server.
  bool get sedangMemuat => _memuat;

  /// Pesan galat kalau catatan gagal dimuat (server mati, dll). Biasanya null.
  String? get galatMuat => _galatMuat;

  /// false kalau catatan terakhir tidak disimpan di server karena izin
  /// "Simpan riwayat tidur" dimatikan (catatan hanya ada sampai keluar).
  bool get terakhirTersimpan => _terakhirTersimpan;

  // ---------------------------------------------------------------------
  // Data
  // ---------------------------------------------------------------------

  List<CatatanTidur> get catatan => List.unmodifiable(_catatan);

  /// Tombol "Catat tidur hari ini" di Dashboard baru muncul mulai hari kedua
  /// pemakaian: pengguna sudah punya catatan dari hari sebelum hari ini.
  /// Sebelum itu, ajakan "Isi jurnal pertama" yang dipakai.
  bool get bolehCatatHariIni =>
      _catatan.isNotEmpty && _catatan.first.tanggal.isBefore(_hariIni());

  /// true kalau hari ini sudah ada catatan (bisa diubah lewat tombol).
  bool get sudahCatatHariIni => _catatan.any((c) => c.tanggal == _hariIni());

  /// Tombol di Dashboard tampil kalau boleh mencatat hari ini (mulai hari
  /// kedua) ATAU hari ini sudah ada catatan yang bisa diubah.
  bool get tampilTombolCatat => bolehCatatHariIni || sudahCatatHariIni;

  /// Catatan terakhir. Kalau belum ada, nilai awal formulir.
  EntriTidur get entri => _catatan.isEmpty ? _awal : _catatan.last.entri;

  /// Semua catatan, yang terlama dulu.
  List<EntriTidur> get riwayat => [for (final c in _catatan) c.entri];

  static DateTime _hariIni() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  /// Catatan dalam [hari] hari terakhir (termasuk hari ini), terlama dulu.
  List<CatatanTidur> catatanHari(int hari) {
    final n = DateTime.now();
    final batas = DateTime(n.year, n.month, n.day - (hari - 1));
    return [
      for (final c in _catatan)
        if (!c.tanggal.isBefore(batas)) c,
    ];
  }

  /// Durasi tidur 7 hari terakhir (menit), terlama dulu.
  /// Hari tanpa catatan bernilai 0.
  List<int> get durasi7Hari {
    final n = DateTime.now();
    final hasil = <int>[];
    for (var k = 6; k >= 0; k--) {
      final hari = DateTime(n.year, n.month, n.day - k);
      var menit = 0;
      for (final c in _catatan) {
        if (c.tanggal == hari) menit = c.entri.durasiMenit;
      }
      hasil.add(menit);
    }
    return hasil;
  }

  /// Sleep Debt = (target x jumlah malam yang dicatat) dikurangi total tidur,
  /// dihitung dari catatan 7 hari terakhir. Tidak pernah negatif.
  int get sleepDebtMenit {
    final c = catatanHari(7);
    if (c.isEmpty) return 0;
    final target = DataContoh.targetJam * 60 * c.length;
    var total = 0;
    for (final x in c) {
      total += x.entri.durasiMenit;
    }
    final selisih = target - total;
    return selisih < 0 ? 0 : selisih;
  }

  int get skor => HitungSkor.total(entri, targetJam: DataContoh.targetJam);

  List<FaktorSkor> get faktor =>
      HitungSkor.faktor(entri, targetJam: DataContoh.targetJam);

  /// Skor catatan sebelum yang terakhir. null kalau baru ada satu catatan.
  int? get skorSebelumnya {
    if (_catatan.length < 2) return null;
    return HitungSkor.total(_catatan[_catatan.length - 2].entri,
        targetJam: DataContoh.targetJam);
  }

  /// Rata-rata selisih jam mulai tidur (menit) pada catatan 7 hari terakhir.
  /// null kalau catatannya kurang dari 2.
  int? get selisihJamTidurMenit {
    final c = catatanHari(7);
    if (c.length < 2) return null;
    final m = <int>[];
    for (final x in c) {
      var v = x.entri.tidur.hour * 60 + x.entri.tidur.minute;
      if (v < 12 * 60) v += 24 * 60; // 00:30 dihitung 24:30
      m.add(v);
    }
    final rata = m.reduce((a, b) => a + b) / m.length;
    var jumlah = 0.0;
    for (final v in m) {
      jumlah += (v - rata).abs();
    }
    return (jumlah / m.length).round();
  }

  /// Konsistensi jadwal 0 sampai 100. null kalau catatannya kurang dari 2.
  int? get konsistensiPersen {
    final d = selisihJamTidurMenit;
    if (d == null) return null;
    return (100 - d * 0.55).round().clamp(0, 100).toInt();
  }

  // ---------------------------------------------------------------------
  // Server
  // ---------------------------------------------------------------------

  /// Ambil semua catatan dari server.
  Future<void> muat() async {
    if (_memuat) return;
    _memuat = true;
    _galatMuat = null;
    notifyListeners();
    try {
      final d = await ServisAuth.instance.panggilAuth('GET', '/jurnal');
      final daftar = d['data'];
      final hasil = <CatatanTidur>[];
      if (daftar is List) {
        for (final x in daftar) {
          if (x is Map<String, dynamic>) {
            final c = _dariJson(x);
            if (c != null) hasil.add(c);
          }
        }
      }
      hasil.sort((a, b) => a.tanggal.compareTo(b.tanggal));
      _catatan = hasil;
    } on GalatAuth catch (e) {
      _galatMuat = e.pesan;
    }
    _memuat = false;
    notifyListeners();
  }

  /// Simpan catatan hari ini ke server. Mengembalikan null kalau berhasil,
  /// atau pesan galat kalau gagal.
  Future<String?> simpan(EntriTidur baru) async {
    final hariIni = _hariIni();
    try {
      final d = await ServisAuth.instance.panggilAuth(
        'POST',
        '/jurnal',
        isi: _keJson(baru, hariIni),
      );
      _terakhirTersimpan = d['tersimpan'] != false;
      final data = d['data'];
      final dariServer = data is Map<String, dynamic> ? _dariJson(data) : null;
      final tanggal = dariServer?.tanggal ?? hariIni;
      _catatan = [
        for (final c in _catatan)
          if (c.tanggal != tanggal) c,
        CatatanTidur(tanggal, baru),
      ]..sort((a, b) => a.tanggal.compareTo(b.tanggal));
      notifyListeners();
      return null;
    } on GalatAuth catch (e) {
      return e.pesan;
    }
  }

  /// Hapus semua catatan di server. null = berhasil, selain itu pesan galat.
  Future<String?> hapusRiwayat() async {
    try {
      await ServisAuth.instance.panggilAuth('DELETE', '/jurnal');
      _catatan = [];
      notifyListeners();
      return null;
    } on GalatAuth catch (e) {
      return e.pesan;
    }
  }

  /// Kosongkan data di aplikasi saja (dipakai saat keluar / ganti akun).
  void bersihkan() {
    _catatan = [];
    _galatMuat = null;
    _memuat = false;
    notifyListeners();
  }

  /// Nama lama, sekarang sama dengan [bersihkan].
  void hapusCatatanSaya() => bersihkan();

  /// Mengisi catatan tanpa server. Hanya untuk tes.
  @visibleForTesting
  void isiCatatanUntukTes(List<CatatanTidur> catatan) {
    _catatan = [...catatan]..sort((a, b) => a.tanggal.compareTo(b.tanggal));
    notifyListeners();
  }

  // ---------------------------------------------------------------------
  // Konversi JSON
  // ---------------------------------------------------------------------

  static String _jam(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  static TimeOfDay? _bacaJam(dynamic v) {
    if (v is! String) return null;
    final p = v.split(':');
    if (p.length < 2) return null;
    final j = int.tryParse(p[0]);
    final m = int.tryParse(p[1]);
    if (j == null || m == null) return null;
    return TimeOfDay(hour: j, minute: m);
  }

  static String _tanggalTeks(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static Map<String, dynamic> _keJson(EntriTidur e, DateTime tanggal) => {
        'tanggal': _tanggalTeks(tanggal),
        'jam_tidur': _jam(e.tidur),
        'jam_bangun': _jam(e.bangun),
        'suasana': e.suasana,
        'stres': e.stres,
        'kafein': e.kafein,
        'kafein_terakhir': e.kafein > 0 ? _jam(e.kafeinTerakhir) : null,
        'aktif': e.aktif,
        'gadget_menit': e.gadgetMenit,
      };

  static CatatanTidur? _dariJson(Map<String, dynamic> j) {
    final t = DateTime.tryParse('${j['tanggal']}');
    final tidur = _bacaJam(j['jam_tidur']);
    final bangun = _bacaJam(j['jam_bangun']);
    if (t == null || tidur == null || bangun == null) return null;
    int angka(dynamic v, int cadangan) =>
        v is int ? v : (int.tryParse('$v') ?? cadangan);
    return CatatanTidur(
      DateTime(t.year, t.month, t.day),
      EntriTidur(
        tidur: tidur,
        bangun: bangun,
        suasana: '${j['suasana'] ?? 'Biasa'}',
        stres: angka(j['stres'], 3),
        kafein: angka(j['kafein'], 0),
        kafeinTerakhir: _bacaJam(j['kafein_terakhir']) ??
            const TimeOfDay(hour: 15, minute: 0),
        aktif: j['aktif'] == true || j['aktif'] == 1,
        gadgetMenit: angka(j['gadget_menit'], 0),
      ),
    );
  }
}

import 'data_contoh.dart';
import 'entri_tidur.dart';
import 'korelasi.dart';
import 'riwayat_tidur.dart';
import 'store_tidur.dart';

/// Pilihan rentang laporan: 7 hari, 30 hari, atau bulan ini.
enum RentangLaporan { tujuhHari, tigaPuluhHari, bulanIni }

extension RentangLaporanTeks on RentangLaporan {
  String get label {
    switch (this) {
      case RentangLaporan.tujuhHari:
        return '7 hari';
      case RentangLaporan.tigaPuluhHari:
        return '30 hari';
      case RentangLaporan.bulanIni:
        return 'Bulan ini';
    }
  }

  /// Jumlah malam yang masuk laporan.
  int get jumlahHari {
    switch (this) {
      case RentangLaporan.tujuhHari:
        return 7;
      case RentangLaporan.tigaPuluhHari:
        return 30;
      case RentangLaporan.bulanIni:
        return DateTime.now().day; // tanggal 1 sampai hari ini
    }
  }
}

/// Bagian mana saja yang ikut masuk ke PDF (kotak centang "Isi laporan").
/// Urutan dan namanya mengikuti bagian di file PDF.
/// (Kepala laporan dan catatan di bagian akhir selalu ikut.)
class IsiLaporan {
  final bool ringkasan; // Ringkasan + tiga kartu angka
  final bool tren; // Grafik Tren Sleep Score
  final bool faktor;
  final bool debt;
  final bool pola; // "Insight dari catatanmu"
  final bool rekomendasi;
  final bool riwayat;

  const IsiLaporan({
    this.ringkasan = true,
    this.tren = true,
    this.faktor = true,
    this.debt = true,
    this.pola = true,
    this.rekomendasi = true,
    this.riwayat = true,
  });

  IsiLaporan ubah({
    bool? ringkasan,
    bool? tren,
    bool? faktor,
    bool? debt,
    bool? pola,
    bool? rekomendasi,
    bool? riwayat,
  }) {
    return IsiLaporan(
      ringkasan: ringkasan ?? this.ringkasan,
      tren: tren ?? this.tren,
      faktor: faktor ?? this.faktor,
      debt: debt ?? this.debt,
      pola: pola ?? this.pola,
      rekomendasi: rekomendasi ?? this.rekomendasi,
      riwayat: riwayat ?? this.riwayat,
    );
  }

  /// Pilih semua / kosongkan semua bagian.
  IsiLaporan semua(bool nilai) => IsiLaporan(
        ringkasan: nilai,
        tren: nilai,
        faktor: nilai,
        debt: nilai,
        pola: nilai,
        rekomendasi: nilai,
        riwayat: nilai,
      );

  bool get kosong => daftarNama.isEmpty;

  bool get semuaDipilih => daftarNama.length == bagian.length;

  /// Semua bagian (berurutan seperti di PDF) beserta status dipilih.
  Map<String, bool> get bagian => {
        'Ringkasan & angka utama': ringkasan,
        'Tren Sleep Score': tren,
        'Sleep Score & faktor': faktor,
        'Sleep Debt': debt,
        'Insight dari catatanmu': pola,
        'Rekomendasi': rekomendasi,
        'Riwayat per malam': riwayat,
      };

  /// Nama bagian yang dipilih, untuk teks ringkasan.
  List<String> get daftarNama => [
        for (final e in bagian.entries)
          if (e.value) e.key,
      ];
}

/// Satu baris hasil pola untuk laporan.
class BarisPola {
  final String judul;
  final String ringkasan;
  const BarisPola(this.judul, this.ringkasan);
}

/// Semua angka yang dipakai di tampilan ringkasan dan di file PDF.
/// Sumbernya sama dengan halaman Grafik & Riwayat (StoreTidur + data contoh).
class LaporanTidur {
  final RentangLaporan rentang;
  final DateTime dibuat;
  final List<MalamRiwayat> malam; // terlama -> hari ini
  final int rataSkor;
  final int rataDurasiMenit;
  final int debtMenit;
  final List<FaktorSkor> faktorRata;
  final List<BarisPola> pola;

  const LaporanTidur._({
    required this.rentang,
    required this.dibuat,
    required this.malam,
    required this.rataSkor,
    required this.rataDurasiMenit,
    required this.debtMenit,
    required this.faktorRata,
    required this.pola,
  });

  static const List<String> _bulanPendek = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static LaporanTidur buat(RentangLaporan rentang) {
    final sekarang = DateTime.now();
    var data = RiwayatTidur.ambil(rentang.jumlahHari);
    if (data.isEmpty && !StoreTidur.instance.kosong) {
      // Tidak ada catatan di rentang ini: pakai catatan terakhir saja.
      final c = StoreTidur.instance.catatan.last;
      data = [
        MalamRiwayat(
          tanggal: c.tanggal,
          entri: c.entri,
          skor: HitungSkor.total(c.entri, targetJam: DataContoh.targetJam),
        ),
      ];
    }
    final entri = [for (final m in data) m.entri];

    // Rata-rata tiap faktor skor.
    final jumlahFaktor = HitungSkor.faktor(StoreTidur.instance.entri).length;
    final total = List<int>.filled(jumlahFaktor, 0);
    final nama = <String>[];
    for (final e in entri) {
      final f = HitungSkor.faktor(e, targetJam: DataContoh.targetJam);
      for (var i = 0; i < f.length; i++) {
        total[i] += f[i].nilai;
        if (nama.length < f.length) nama.add(f[i].nama);
      }
    }
    final faktorRata = [
      for (var i = 0; i < jumlahFaktor; i++)
        FaktorSkor(
          i < nama.length ? nama[i] : '',
          entri.isEmpty ? 0 : (total[i] / entri.length).round(),
        ),
    ];

    // Sleep Debt. Untuk 7 hari memakai angka yang sama dengan halaman
    // Score & Debt. Rentang lain: target x jumlah malam dikurangi total tidur.
    int debt;
    if (rentang == RentangLaporan.tujuhHari) {
      debt = StoreTidur.instance.sleepDebtMenit;
    } else {
      final target = DataContoh.targetJam * 60 * data.length;
      var jumlah = 0;
      for (final m in data) {
        jumlah += m.durasiMenit;
      }
      debt = target - jumlah;
      if (debt < 0) debt = 0;
    }

    final kafein = Korelasi.kafein(entri);
    final layar = Korelasi.layar(entri);
    final aktivitas = Korelasi.aktivitas(entri);
    final stres = Korelasi.stres(entri);
    final suasana = Korelasi.suasana(entri);

    return LaporanTidur._(
      rentang: rentang,
      dibuat: sekarang,
      malam: data,
      rataSkor: RiwayatTidur.rataSkor(data),
      rataDurasiMenit: RiwayatTidur.rataDurasiMenit(data),
      debtMenit: debt,
      faktorRata: faktorRata,
      pola: [
        BarisPola('Kafein sore', kafein.ringkasan),
        BarisPola('Layar sebelum tidur', layar.ringkasan),
        BarisPola('Aktivitas fisik', aktivitas.ringkasan),
        BarisPola('Tingkat stres', stres.ringkasan),
        BarisPola('Suasana hati', suasana.ringkasan),
      ],
    );
  }

  String get rataDurasiTeks => EntriTidur.formatDurasi(rataDurasiMenit);
  String get debtTeks =>
      debtMenit == 0 ? '0m' : EntriTidur.formatDurasi(debtMenit);

  /// Contoh: "4-10 Nov 2026". [pemisah] di layar memakai en dash,
  /// di PDF memakai tanda hubung biasa.
  String periode({String pemisah = '–'}) {
    final a = malam.isEmpty ? dibuat : malam.first.tanggal;
    final b = malam.isEmpty ? dibuat : malam.last.tanggal;
    final bln = _bulanPendek[b.month - 1];
    if (a.month == b.month && a.year == b.year) {
      if (a.day == b.day) return '${b.day} $bln ${b.year}';
      return '${a.day}$pemisah${b.day} $bln ${b.year}';
    }
    return '${a.day} ${_bulanPendek[a.month - 1]} ${a.year} $pemisah '
        '${b.day} $bln ${b.year}';
  }

  String get namaFile {
    final b = malam.isEmpty ? dibuat : malam.last.tanggal;
    final bulan = b.month.toString().padLeft(2, '0');
    final hari = b.day.toString().padLeft(2, '0');
    return 'laporan-tidur-somniva-${b.year}$bulan$hari.pdf';
  }
}

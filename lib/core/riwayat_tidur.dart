import 'data_contoh.dart';
import 'entri_tidur.dart';
import 'format_tanggal.dart';
import 'store_tidur.dart';

/// Satu malam di halaman Grafik & Riwayat.
class MalamRiwayat {
  final DateTime tanggal;
  final EntriTidur entri;
  final int skor;

  const MalamRiwayat({
    required this.tanggal,
    required this.entri,
    required this.skor,
  });

  int get durasiMenit => entri.durasiMenit;
}

/// Menyusun riwayat tidur untuk 7, 30, atau 90 hari terakhir.
/// Hanya malam yang benar-benar dicatat pengguna; hari tanpa catatan
/// tidak ditampilkan.
class RiwayatTidur {
  RiwayatTidur._();

  /// Hasil diurutkan dari yang terlama ke hari ini. Bisa kosong.
  static List<MalamRiwayat> ambil(int hari) {
    return [
      for (final c in StoreTidur.instance.catatanHari(hari))
        MalamRiwayat(
          tanggal: c.tanggal,
          entri: c.entri,
          skor: HitungSkor.total(c.entri, targetJam: DataContoh.targetJam),
        ),
    ];
  }

  static int rataSkor(List<MalamRiwayat> data) {
    if (data.isEmpty) return 0;
    var total = 0;
    for (final d in data) {
      total += d.skor;
    }
    return (total / data.length).round();
  }

  static int rataDurasiMenit(List<MalamRiwayat> data) {
    if (data.isEmpty) return 0;
    var total = 0;
    for (final d in data) {
      total += d.durasiMenit;
    }
    return (total / data.length).round();
  }

  /// Label sumbu X. 7 hari: Sel, Rab, ... ; 30/90 hari: "10/11" tiap
  /// beberapa titik, sisanya kosong supaya tidak berdesakan.
  static List<String> label(List<MalamRiwayat> data) {
    final n = data.length;
    if (n <= 7) {
      return [for (final d in data) FormatTanggal.hariPendek(d.tanggal)];
    }
    final langkah = (n / 6).ceil();
    return [
      for (var i = 0; i < n; i++)
        (n - 1 - i) % langkah == 0
            ? '${data[i].tanggal.day}/${data[i].tanggal.month}'
            : '',
    ];
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:somniva/core/data_contoh.dart';
import 'package:somniva/core/entri_tidur.dart';
import 'package:somniva/core/store_tidur.dart';

/// Entri dengan jam tidur dan bangun tertentu; isian lain tidak memengaruhi
/// perhitungan yang diuji di sini.
EntriTidur _entri(TimeOfDay tidur, TimeOfDay bangun) => EntriTidur(
      tidur: tidur,
      bangun: bangun,
      suasana: 'Tenang',
      stres: 3,
      kafein: 0,
      kafeinTerakhir: const TimeOfDay(hour: 15, minute: 0),
      aktif: true,
      gadgetMenit: 0,
    );

/// Catatan [hariLalu] hari sebelum hari ini (0 = hari ini).
CatatanTidur _catatan(int hariLalu, EntriTidur e) {
  final n = DateTime.now();
  return CatatanTidur(DateTime(n.year, n.month, n.day - hariLalu), e);
}

const _jam23 = TimeOfDay(hour: 23, minute: 0);
const _jam01 = TimeOfDay(hour: 1, minute: 0);
const _jam06 = TimeOfDay(hour: 6, minute: 0);

void main() {
  final store = StoreTidur.instance;

  setUp(() => store.bersihkan());

  group('status catatan', () {
    test('pengguna baru belum punya catatan dan tombol catat tidak tampil', () {
      expect(store.kosong, isTrue);
      expect(store.sudahCatatHariIni, isFalse);
      expect(store.bolehCatatHariIni, isFalse);
      expect(store.tampilTombolCatat, isFalse);
    });

    test('catatan hanya dari hari ini: belum boleh catat, tapi bisa diubah', () {
      store.isiCatatanUntukTes([_catatan(0, _entri(_jam23, _jam06))]);

      expect(store.sudahCatatHariIni, isTrue);
      expect(store.bolehCatatHariIni, isFalse);
      expect(store.tampilTombolCatat, isTrue);
    });

    test('ada catatan kemarin tapi belum hari ini: boleh catat', () {
      store.isiCatatanUntukTes([_catatan(1, _entri(_jam23, _jam06))]);

      expect(store.sudahCatatHariIni, isFalse);
      expect(store.bolehCatatHariIni, isTrue);
      expect(store.tampilTombolCatat, isTrue);
    });

    test('bersihkan mengosongkan catatan', () {
      store.isiCatatanUntukTes([_catatan(0, _entri(_jam23, _jam06))]);
      store.bersihkan();

      expect(store.kosong, isTrue);
      expect(store.galatMuat, isNull);
      expect(store.sedangMemuat, isFalse);
    });
  });

  group('data catatan', () {
    test('catatan diurutkan dari yang terlama', () {
      final lama = _entri(_jam23, _jam06);
      final baru = _entri(_jam01, _jam06);
      store.isiCatatanUntukTes([_catatan(0, baru), _catatan(2, lama)]);

      expect(store.riwayat, [lama, baru]);
    });

    test('entri adalah catatan terakhir', () {
      final terbaru = _entri(_jam01, _jam06);
      store.isiCatatanUntukTes([
        _catatan(1, _entri(_jam23, _jam06)),
        _catatan(0, terbaru),
      ]);

      expect(store.entri, terbaru);
    });

    test('catatanHari hanya mengambil catatan dalam rentang hari', () {
      store.isiCatatanUntukTes([
        _catatan(10, _entri(_jam23, _jam06)),
        _catatan(2, _entri(_jam23, _jam06)),
        _catatan(0, _entri(_jam23, _jam06)),
      ]);

      expect(store.catatanHari(3).length, 2);
      expect(store.catatanHari(1).length, 1);
      expect(store.catatanHari(30).length, 3);
    });

    test('daftar catatan dari luar tidak bisa diubah', () {
      store.isiCatatanUntukTes([_catatan(0, _entri(_jam23, _jam06))]);

      expect(() => store.catatan.clear(), throwsUnsupportedError);
    });
  });

  group('durasi 7 hari', () {
    test('selalu tujuh nilai, hari tanpa catatan bernilai 0', () {
      final e = _entri(_jam23, _jam06);
      store.isiCatatanUntukTes([_catatan(0, e), _catatan(2, e)]);

      final d = store.durasi7Hari;
      expect(d.length, 7);
      expect(d.last, e.durasiMenit);
      expect(d[4], e.durasiMenit);
      expect(d[5], 0);
      expect(d.first, 0);
    });

    test('tanpa catatan semuanya 0', () {
      expect(store.durasi7Hari, List.filled(7, 0));
    });
  });

  group('sleep debt', () {
    int hitung(List<EntriTidur> daftar) {
      final target = DataContoh.targetJam * 60 * daftar.length;
      final total = daftar.fold<int>(0, (a, e) => a + e.durasiMenit);
      return target > total ? target - total : 0;
    }

    test('tanpa catatan nol', () {
      expect(store.sleepDebtMenit, 0);
    });

    test('tidur kurang dari target menghasilkan utang', () {
      final pendek = _entri(_jam01, _jam06);
      store.isiCatatanUntukTes([_catatan(1, pendek), _catatan(0, pendek)]);

      expect(store.sleepDebtMenit, greaterThan(0));
      expect(store.sleepDebtMenit, hitung([pendek, pendek]));
    });

    test('tidur melebihi target tidak pernah negatif', () {
      final panjang = _entri(
        const TimeOfDay(hour: 20, minute: 0),
        const TimeOfDay(hour: 10, minute: 0),
      );
      store.isiCatatanUntukTes([_catatan(0, panjang)]);

      expect(store.sleepDebtMenit, 0);
    });

    test('catatan lebih dari 7 hari lalu tidak dihitung', () {
      final pendek = _entri(_jam01, _jam06);
      store.isiCatatanUntukTes([_catatan(20, pendek), _catatan(0, pendek)]);

      expect(store.sleepDebtMenit, hitung([pendek]));
    });
  });

  group('konsistensi jadwal', () {
    test('kurang dari dua catatan: belum bisa dihitung', () {
      expect(store.selisihJamTidurMenit, isNull);
      expect(store.konsistensiPersen, isNull);

      store.isiCatatanUntukTes([_catatan(0, _entri(_jam23, _jam06))]);
      expect(store.selisihJamTidurMenit, isNull);
      expect(store.konsistensiPersen, isNull);
    });

    test('jam tidur sama setiap malam: konsistensi 100', () {
      final e = _entri(_jam23, _jam06);
      store.isiCatatanUntukTes([_catatan(1, e), _catatan(0, e)]);

      expect(store.selisihJamTidurMenit, 0);
      expect(store.konsistensiPersen, 100);
    });

    test('lewat tengah malam dihitung berkelanjutan (23:00 dan 01:00)', () {
      store.isiCatatanUntukTes([
        _catatan(1, _entri(_jam23, _jam06)),
        _catatan(0, _entri(_jam01, _jam06)),
      ]);

      // 23:00 = 1380 menit, 01:00 dihitung 25:00 = 1500 menit.
      // Rata-rata 1440, simpangan rata-rata 60 menit.
      expect(store.selisihJamTidurMenit, 60);
      expect(store.konsistensiPersen, 67);
    });

    test('konsistensi tidak pernah di bawah 0', () {
      store.isiCatatanUntukTes([
        _catatan(1, _entri(const TimeOfDay(hour: 12, minute: 0), _jam06)),
        _catatan(0, _entri(const TimeOfDay(hour: 5, minute: 0), _jam06)),
      ]);

      expect(store.konsistensiPersen, inInclusiveRange(0, 100));
    });
  });

  group('skor', () {
    int skorDari(EntriTidur e) =>
        HitungSkor.total(e, targetJam: DataContoh.targetJam);

    test('skor mengikuti entri terakhir dan target tidur aplikasi', () {
      final e = _entri(_jam23, _jam06);
      store.isiCatatanUntukTes([_catatan(0, e)]);

      expect(store.skor, skorDari(e));
      expect(store.faktor.length, 6);
    });

    test('skor sebelumnya kosong kalau baru satu catatan', () {
      store.isiCatatanUntukTes([_catatan(0, _entri(_jam23, _jam06))]);

      expect(store.skorSebelumnya, isNull);
    });

    test('skor sebelumnya adalah skor catatan kedua dari belakang', () {
      final kemarin = _entri(_jam23, _jam06);
      final hariIni = _entri(_jam01, _jam06);
      store.isiCatatanUntukTes([_catatan(1, kemarin), _catatan(0, hariIni)]);

      expect(store.skorSebelumnya, skorDari(kemarin));
      expect(store.skor, skorDari(hariIni));
    });
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:somniva/core/entri_tidur.dart';

/// Entri ideal: tidur 22:30, bangun 06:30 (8 jam), tanpa kafein dan layar,
/// stres paling rendah. Tiap tes mengubah satu hal saja dari dasar ini.
EntriTidur _ideal() => const EntriTidur(
      tidur: TimeOfDay(hour: 22, minute: 30),
      bangun: TimeOfDay(hour: 6, minute: 30),
      suasana: 'Tenang',
      stres: 1,
      kafein: 0,
      kafeinTerakhir: TimeOfDay(hour: 15, minute: 0),
      aktif: true,
      gadgetMenit: 0,
    );

TimeOfDay _jam(int h, [int m = 0]) => TimeOfDay(hour: h, minute: m);

/// Nilai satu faktor menurut urutan di [HitungSkor.faktor].
int _nilai(EntriTidur e, int indeks, {int target = 8, int selisih = 40}) =>
    HitungSkor.faktor(e, targetJam: target, selisihJadwalMenit: selisih)[indeks]
        .nilai;

const _durasi = 0;
const _konsistensi = 1;
const _mulai = 2;
const _kafein = 3;
const _gadget = 4;
const _stres = 5;

void main() {
  group('EntriTidur', () {
    test('durasi melewati tengah malam', () {
      final e = _ideal().salin(tidur: _jam(23), bangun: _jam(6, 15));
      expect(e.durasiMenit, 435);
    });

    test('durasi di hari yang sama', () {
      final e = _ideal().salin(tidur: _jam(13), bangun: _jam(14, 30));
      expect(e.durasiMenit, 90);
    });

    test('jam tidur sama dengan jam bangun dihitung 24 jam', () {
      final e = _ideal().salin(tidur: _jam(7), bangun: _jam(7));
      expect(e.durasiMenit, 24 * 60);
    });

    test('formatDurasi', () {
      expect(EntriTidur.formatDurasi(435), '7j 15m');
      expect(EntriTidur.formatDurasi(120), '2j');
      expect(EntriTidur.formatDurasi(40), '40m');
      expect(EntriTidur.formatDurasi(0), '0m');
    });

    test('formatJam memakai dua digit', () {
      expect(EntriTidur.formatJam(_jam(6, 5)), '06:05');
      expect(EntriTidur.formatJam(_jam(23, 0)), '23:00');
    });

    test('teks durasi dan rentang', () {
      final e = _ideal().salin(tidur: _jam(23), bangun: _jam(6, 15));
      expect(e.durasiTeks, '7j 15m');
      expect(e.rentangTeks, '23:00–06:15');
    });

    test('salin hanya mengubah isian yang diberikan', () {
      final asli = _ideal();
      final baru = asli.salin(stres: 4);

      expect(baru.stres, 4);
      expect(baru.tidur, asli.tidur);
      expect(baru.suasana, asli.suasana);
      expect(baru.gadgetMenit, asli.gadgetMenit);
    });
  });

  group('HitungSkor: struktur', () {
    test('enam faktor dengan urutan tetap', () {
      final nama = HitungSkor.faktor(_ideal()).map((f) => f.nama).toList();
      expect(nama, [
        'Durasi tidur',
        'Konsistensi jadwal',
        'Waktu mulai tidur',
        'Kafein',
        'Gadget sebelum tidur',
        'Tingkat stres',
      ]);
    });

    test('bobot berjumlah 1 dan sebanyak faktor', () {
      expect(HitungSkor.bobot.length, 6);
      expect(HitungSkor.bobot.reduce((a, b) => a + b), closeTo(1.0, 1e-9));
    });

    test('entri ideal dengan jadwal konsisten bernilai 100', () {
      expect(HitungSkor.total(_ideal(), selisihJadwalMenit: 0), 100);
    });
  });

  group('HitungSkor: durasi', () {
    test('tepat target bernilai 100', () {
      expect(_nilai(_ideal(), _durasi), 100);
    });

    test('kurang satu jam dari target turun 18 poin', () {
      final e = _ideal().salin(tidur: _jam(23), bangun: _jam(6));
      expect(_nilai(e, _durasi), 82);
    });

    test('targetJam ikut menggeser penilaian', () {
      final e = _ideal().salin(tidur: _jam(23), bangun: _jam(6));
      expect(_nilai(e, _durasi, target: 7), 100);
    });

    test('jauh dari target tidak pernah di bawah 0', () {
      final e = _ideal().salin(tidur: _jam(18), bangun: _jam(10));
      expect(_nilai(e, _durasi), 0);
    });
  });

  group('HitungSkor: konsistensi', () {
    test('selisih jadwal bawaan 40 menit bernilai 78', () {
      expect(_nilai(_ideal(), _konsistensi), 78);
    });

    test('tanpa selisih bernilai 100', () {
      expect(_nilai(_ideal(), _konsistensi, selisih: 0), 100);
    });

    test('selisih sangat besar dibatasi di 0', () {
      expect(_nilai(_ideal(), _konsistensi, selisih: 200), 0);
    });
  });

  group('HitungSkor: waktu mulai tidur', () {
    test('tepat 22:30 bernilai 100', () {
      expect(_nilai(_ideal(), _mulai), 100);
    });

    test('22:00 dan 23:00', () {
      expect(_nilai(_ideal().salin(tidur: _jam(22)), _mulai), 74);
      expect(_nilai(_ideal().salin(tidur: _jam(23)), _mulai), 74);
    });

    test('lewat tengah malam dihitung berkelanjutan (00:00 setara 24:00)', () {
      expect(_nilai(_ideal().salin(tidur: _jam(0)), _mulai), 22);
    });

    test('terlalu larut dibatasi di 0', () {
      expect(_nilai(_ideal().salin(tidur: _jam(2)), _mulai), 0);
    });
  });

  group('HitungSkor: kafein', () {
    test('tanpa kafein bernilai 100 walau jam terakhirnya larut', () {
      final e = _ideal().salin(kafein: 0, kafeinTerakhir: _jam(22));
      expect(_nilai(e, _kafein), 100);
    });

    test('dua cangkir sebelum jam 14:00 hanya dipotong per cangkir', () {
      final e = _ideal().salin(kafein: 2, kafeinTerakhir: _jam(10));
      expect(_nilai(e, _kafein), 84);
    });

    test('tepat 14:00 belum dianggap terlambat', () {
      final e = _ideal().salin(kafein: 2, kafeinTerakhir: _jam(14));
      expect(_nilai(e, _kafein), 84);
    });

    test('minum setelah 14:00 dipotong lagi', () {
      final e = _ideal().salin(kafein: 2, kafeinTerakhir: _jam(16));
      expect(_nilai(e, _kafein), 65);
    });

    test('banyak kafein malam hari dibatasi di 0', () {
      final e = _ideal().salin(kafein: 8, kafeinTerakhir: _jam(23));
      expect(_nilai(e, _kafein), 0);
    });
  });

  group('HitungSkor: gadget dan stres', () {
    test('makin lama layar makin rendah', () {
      expect(_nilai(_ideal().salin(gadgetMenit: 0), _gadget), 100);
      expect(_nilai(_ideal().salin(gadgetMenit: 100), _gadget), 65);
      expect(_nilai(_ideal().salin(gadgetMenit: 240), _gadget), 16);
    });

    test('makin tinggi stres makin rendah', () {
      expect(_nilai(_ideal().salin(stres: 1), _stres), 100);
      expect(_nilai(_ideal().salin(stres: 3), _stres), 88);
      expect(_nilai(_ideal().salin(stres: 5), _stres), 76);
    });
  });

  group('HitungSkor: total', () {
    test('contoh jurnal bawaan aplikasi bernilai 83', () {
      const e = EntriTidur(
        tidur: TimeOfDay(hour: 23, minute: 0),
        bangun: TimeOfDay(hour: 6, minute: 15),
        suasana: 'Tenang',
        stres: 3,
        kafein: 2,
        kafeinTerakhir: TimeOfDay(hour: 15, minute: 30),
        aktif: true,
        gadgetMenit: 100,
      );

      final nilai = HitungSkor.faktor(e).map((f) => f.nilai).toList();
      expect(nilai, [87, 78, 74, 70, 65, 88]);
      expect(HitungSkor.total(e), 83);
    });

    test('skor selalu di antara 0 dan 100', () {
      final terburuk = _ideal().salin(
        tidur: _jam(3),
        bangun: _jam(4),
        stres: 5,
        kafein: 8,
        kafeinTerakhir: _jam(23),
        gadgetMenit: 240,
      );

      expect(HitungSkor.total(terburuk, selisihJadwalMenit: 300),
          inInclusiveRange(0, 100));
      expect(HitungSkor.total(_ideal(), selisihJadwalMenit: 0),
          inInclusiveRange(0, 100));
    });

    test('kebiasaan yang lebih baik menghasilkan skor lebih tinggi', () {
      final buruk = _ideal().salin(kafein: 4, kafeinTerakhir: _jam(20), stres: 5);
      expect(HitungSkor.total(_ideal()), greaterThan(HitungSkor.total(buruk)));
    });
  });
}

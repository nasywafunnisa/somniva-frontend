import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/store_tema.dart';
import '../../core/app_colors.dart';
import '../../core/data_contoh.dart';
import '../../core/nav_app.dart';
import '../../core/rekomendasi.dart';
import '../../core/store_tidur.dart';
import '../../shared/kartu_somniva.dart';
import '../../shared/tombol_somniva.dart';
import '../pengingat/aksi_pengingat.dart';
import 'bagian_rekomendasi.dart';

/// Rekomendasi Waktu Tidur untuk WEB (desain: Website UI 07).
class RekomendasiWeb extends StatefulWidget {
  const RekomendasiWeb({super.key});

  @override
  State<RekomendasiWeb> createState() => _RekomendasiWebState();
}

class _RekomendasiWebState extends State<RekomendasiWeb> {
  int _pilih = 1; // 22:30 (saran utama)
  final List<bool> _centang = [true, true, true];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: StoreTidur.instance,
      builder: (context, _) => _isi(context),
    );
  }

  Widget _isi(BuildContext context) {
    final tidur = Rekomendasi.pilihan[_pilih];

    return LayoutBuilder(
      builder: (context, box) {
        final sempit = box.maxWidth < 900;
        final kartuWaktu = _kartuWaktu(tidur);
        final kartuDasar = _kartuDasar(tidur);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _kepala(context),
            const SizedBox(height: 22),
            if (sempit) ...[
              kartuWaktu,
              const SizedBox(height: 18),
              kartuDasar,
            ] else
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: kartuWaktu),
                    const SizedBox(width: 20),
                    Expanded(child: kartuDasar),
                  ],
                ),
              ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 16,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: 300,
                  child: TombolUtama(
                    teks: 'Aktifkan pengingat di aplikasi',
                    onTap: () => aktifkanPengingatDariRekomendasi(
                      context,
                      tidur,
                      denganTombolAtur: false,
                    ),
                  ),
                ),
                SizedBox(
                  width: 240,
                  child: TombolGaris(
                    teks: 'Lihat Program 14 Hari',
                    onTap: () =>
                        NavApp.menuWeb.value = 5, // 5 = Program 14 Hari
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _kartuAlur(tidur, sempit),
            const SizedBox(height: 16),
            const Text(
              'Saran edukatif berdasarkan catatanmu, bukan anjuran medis.',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: AppColors.teksSekunder,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _kepala(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Berdasarkan target dan riwayatmu',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w500,
                  color: AppColors.teksSekunder,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Rekomendasi Waktu Tidur',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  color: AppColors.hijauGelap,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Material(
          color: AppColors.krim,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: StoreTema.instance.balik,
            child: const SizedBox(
              width: 46,
              height: 46,
              child: Icon(Icons.dark_mode_outlined,
                  size: 20, color: AppColors.hijauGelap),
            ),
          ),
        ),
      ],
    );
  }

  Widget _kartuWaktu(int tidur) {
    return KartuSomniva(
      warna: AppColors.hijauPastel,
      radius: 30,
      padding: const EdgeInsets.fromLTRB(28, 32, 28, 30),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Malam ini sebaiknya tidur pukul',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.hijauGelap,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            Rekomendasi.jam(tidur),
            style: const TextStyle(
              fontSize: 100,
              fontWeight: FontWeight.w800,
              height: 1.1,
              letterSpacing: -2,
              color: AppColors.hijauGelap,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            Rekomendasi.ringkasan(tidur),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              height: 1.4,
              color: AppColors.hijauGelap,
            ),
          ),
          const SizedBox(height: 20),
          PilihJamTidur(
            terpilih: _pilih,
            onPilih: (i) => setState(() => _pilih = i),
          ),
        ],
      ),
    );
  }

  Widget _kartuDasar(int tidur) {
    final windDown = Rekomendasi.windDown(tidur);
    final durasi = Rekomendasi.durasi(tidur);

    final baris = <String>[
      'Target tidur ${DataContoh.targetJam} jam, dihitung mundur dari jam bangun ${Rekomendasi.jam(Rekomendasi.bangunMenit)}',
      Rekomendasi.kalimatRiwayat(),
      StoreTidur.instance.sleepDebtMenit == 0
          ? 'Tidak ada Sleep Debt, pertahankan jadwal tidurmu'
          : '${Rekomendasi.judulDebt()} dicicil bertahap',
    ];

    return KartuSomniva(
      radius: 30,
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Dasar rekomendasi',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.hijauGelap,
            ),
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < baris.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  KotakCentang(
                    ukuran: 36,
                    centang: _centang[i],
                    onTap: () => setState(() => _centang[i] = !_centang[i]),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      baris[i],
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        height: 1.35,
                        color: AppColors.hijauGelap,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 6),
          // Bar: wind-down (pucat) lalu siklus tidur 90 menit (hijau tua).
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: SizedBox(
              height: 34,
              child: Row(
                children: [
                  Expanded(
                    flex: Rekomendasi.windDownMenit,
                    child: Container(color: AppColors.hijauPastel),
                  ),
                  for (var k = 0; k < _siklus(durasi); k++) ...[
                    const SizedBox(width: 3),
                    Expanded(
                      flex: _panjangSiklus(durasi, k),
                      child: Container(color: AppColors.hijauTua),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _labelBar('${Rekomendasi.jam(windDown)} Wind-down'),
              _labelBar('${Rekomendasi.jam(tidur)} Tidur'),
              _labelBar('${Rekomendasi.jam(Rekomendasi.bangunMenit)} Bangun'),
            ],
          ),
        ],
      ),
    );
  }

  static const int _menitSiklus = 90;

  /// Jumlah siklus tidur 90 menit (dibulatkan ke atas).
  int _siklus(int durasi) => (durasi / _menitSiklus).ceil();

  /// Panjang siklus ke-[k] (siklus terakhir bisa lebih pendek).
  int _panjangSiklus(int durasi, int k) {
    final sisa = durasi - k * _menitSiklus;
    return sisa >= _menitSiklus ? _menitSiklus : (sisa < 1 ? 1 : sisa);
  }

  Widget _kartuAlur(int tidur, bool sempit) {
    final windDown = Rekomendasi.windDown(tidur);
    final durasi = Rekomendasi.durasi(tidur);
    final jam = durasi ~/ 60;
    final menit = durasi % 60;

    final dial = SizedBox(
      width: 230,
      height: 230,
      child: _JamTidur(
        tidurMenit: tidur,
        bangunMenit: Rekomendasi.bangunMenit,
        durasi: durasi,
        teksDurasi: menit == 0 ? '$jam j' : '${jam}j ${menit}m',
      ),
    );

    final langkah = <List<String>>[
      [Rekomendasi.jam(windDown), 'Redupkan lampu rumah'],
      [Rekomendasi.jam(windDown + 10), 'Letakkan HP jauh dari kasur'],
      [
        Rekomendasi.jam(windDown + 20),
        'Minum air hangat atau peregangan ringan'
      ],
    ];

    Widget kotak(List<String> l) => Container(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
          decoration: BoxDecoration(
            color: AppColors.krim,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l[0],
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.hijauSedang,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l[1],
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w500,
                  color: AppColors.hijauGelap,
                ),
              ),
            ],
          ),
        );

    final isi = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Alur malam ini',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppColors.hijauGelap,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Wind-down ${Rekomendasi.jam(windDown)}–${Rekomendasi.jam(tidur)}, lalu tidur sekitar ${_siklus(durasi)} siklus (1 siklus ≈ 90 menit, perkiraan)',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.teksSekunder,
          ),
        ),
        const SizedBox(height: 16),
        if (sempit)
          for (final l in langkah) ...[
            kotak(l),
            const SizedBox(height: 10),
          ]
        else
          Row(
            children: [
              for (var i = 0; i < langkah.length; i++) ...[
                if (i > 0) const SizedBox(width: 14),
                Expanded(child: kotak(langkah[i])),
              ],
            ],
          ),
      ],
    );

    return KartuSomniva(
      radius: 30,
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 28),
      child: sempit
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(child: dial),
                const SizedBox(height: 18),
                isi,
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                dial,
                const SizedBox(width: 32),
                Expanded(child: isi),
              ],
            ),
    );
  }

  Widget _labelBar(String t) {
    return Text(
      t,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: AppColors.teksSekunder,
      ),
    );
  }
}

/// Jam 24 jam berbentuk lingkaran: 00 di atas, 06 kanan, 12 bawah, 18 kiri.
/// Busur tebal = lama tidur dari jam tidur sampai jam bangun.
class _JamTidur extends StatelessWidget {
  final int tidurMenit;
  final int bangunMenit;
  final int durasi;
  final String teksDurasi;

  const _JamTidur({
    required this.tidurMenit,
    required this.bangunMenit,
    required this.durasi,
    required this.teksDurasi,
  });

  static const double _jari = 82;

  /// Posisi di lingkaran untuk [menit] (0 = atas, searah jarum jam).
  Offset _titik(int menit, double jari, Offset pusat) {
    final t = (menit % 1440) / 1440 * 2 * math.pi;
    return Offset(pusat.dx + jari * math.sin(t), pusat.dy - jari * math.cos(t));
  }

  Widget _penanda(Offset p, IconData ikon) {
    return Positioned(
      left: p.dx - 14,
      top: p.dy - 14,
      child: Container(
        width: 28,
        height: 28,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Color(0x262F3A2B),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Icon(ikon, size: 16, color: AppColors.hijauTua),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const pusat = Offset(115, 115);
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _JamTidurPainter(
              tidurMenit: tidurMenit,
              durasi: durasi,
              jari: _jari,
            ),
          ),
        ),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                teksDurasi,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: AppColors.hijauGelap,
                ),
              ),
              const Text(
                'waktu tidur',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.teksSekunder,
                ),
              ),
            ],
          ),
        ),
        _penanda(_titik(tidurMenit, _jari, pusat), Icons.nightlight_round),
        _penanda(_titik(bangunMenit, _jari, pusat), Icons.wb_sunny_rounded),
      ],
    );
  }
}

class _JamTidurPainter extends CustomPainter {
  final int tidurMenit;
  final int durasi;
  final double jari;

  _JamTidurPainter({
    required this.tidurMenit,
    required this.durasi,
    required this.jari,
  });

  void _teks(Canvas canvas, String t, Offset tengah) {
    final tp = TextPainter(
      text: TextSpan(
        text: t,
        style: const TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppColors.teksSekunder,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, tengah - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final pusat = Offset(size.width / 2, size.height / 2);
    final rect = Rect.fromCircle(center: pusat, radius: jari);

    // Cincin dasar (24 jam).
    canvas.drawCircle(
      pusat,
      jari,
      Paint()
        ..color = AppColors.hijauPastel
        ..style = PaintingStyle.stroke
        ..strokeWidth = 16,
    );

    // Busur lama tidur.
    final awal = (tidurMenit % 1440) / 1440 * 2 * math.pi - math.pi / 2;
    final sapu = durasi / 1440 * 2 * math.pi;
    canvas.drawArc(
      rect,
      awal,
      sapu,
      false,
      Paint()
        ..color = AppColors.hijauTua
        ..style = PaintingStyle.stroke
        ..strokeWidth = 16
        ..strokeCap = StrokeCap.round,
    );

    // Label jam di luar cincin.
    final luar = jari + 26;
    _teks(canvas, '00', pusat + Offset(0, -luar));
    _teks(canvas, '06', pusat + Offset(luar, 0));
    _teks(canvas, '12', pusat + Offset(0, luar));
    _teks(canvas, '18', pusat + Offset(-luar, 0));
  }

  @override
  bool shouldRepaint(covariant _JamTidurPainter old) =>
      old.tidurMenit != tidurMenit || old.durasi != durasi || old.jari != jari;
}

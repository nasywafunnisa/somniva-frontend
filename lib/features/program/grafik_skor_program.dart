import 'package:flutter/material.dart';
import '../../core/app_colors.dart';

/// Diagram batang "Skor tidur selama program" (web, Program 14 Hari).
/// Skor per hari adalah DATA CONTOH; batang tampil sampai hari berjalan.
class GrafikSkorProgram extends StatelessWidget {
  final int hari; // hari program berjalan (1 sampai 14)
  const GrafikSkorProgram({super.key, required this.hari});

  static const int skorAwal = 72;
  static const List<int> skor = [
    75,
    77,
    78,
    79,
    81,
    82,
    83,
    84,
    85,
    86,
    87,
    88,
    89,
    90,
  ];

  /// Rata-rata skor dari Hari 1 sampai [hari].
  static int rataRata(int hari) {
    final n = hari.clamp(1, skor.length);
    final jumlah = skor.take(n).fold<int>(0, (a, b) => a + b);
    return (jumlah / n).round();
  }

  static int naik(int hari) => rataRata(hari) - skorAwal;

  static const double _tinggiPlot = 210;
  static const double _ruangLabel = 22;
  static const double _min = 55;
  static const double _maks = 95;

  double _tinggi(num s) {
    final f = ((s - _min) / (_maks - _min)).clamp(0.05, 1.0);
    return f * (_tinggiPlot - _ruangLabel);
  }

  @override
  Widget build(BuildContext context) {
    final n = skor.length;
    final yAwal = _tinggi(skorAwal);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Skor tidur selama program',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: AppColors.hijauGelap,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Skor awal $skorAwal → rata-rata sekarang ${rataRata(hari)}',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: AppColors.teksSekunder,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.hijauPastel,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                '${naik(hari) >= 0 ? '+' : ''}${naik(hari)} poin',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.hijauGelap,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: _tinggiPlot,
          child: Stack(
            children: [
              Positioned.fill(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var i = 0; i < n; i++)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: _batang(i),
                        ),
                      ),
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: yAwal - 1,
                height: 2,
                child: CustomPaint(painter: _GarisPutus()),
              ),
              Positioned(
                left: 4,
                bottom: yAwal + 6,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Skor awal $skorAwal',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.hijauTua,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var i = 0; i < n; i++)
              Expanded(
                child: Center(
                  child: Text(
                    '${i + 1}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight:
                          i == hari - 1 ? FontWeight.w800 : FontWeight.w500,
                      color: i == hari - 1
                          ? AppColors.hijauGelap
                          : AppColors.teksSekunder,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _batang(int i) {
    final ada = i < hari;
    if (!ada) {
      // Hari yang belum dijalani: batang pendek pucat.
      return Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          height: 8,
          decoration: BoxDecoration(
            color: AppColors.hijauMuda,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
      );
    }
    final aktif = i == hari - 1;
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          '${skor[i]}',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.teksSekunder,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          height: _tinggi(skor[i]),
          decoration: BoxDecoration(
            color: aktif ? AppColors.hijauTua : AppColors.hijauSedang,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(10),
              bottom: Radius.circular(5),
            ),
          ),
        ),
      ],
    );
  }
}

/// Garis putus-putus horizontal (penanda skor awal).
class _GarisPutus extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = AppColors.hijauGelap.withAlpha(0xB0)
      ..strokeWidth = 1.6;
    double x = 0;
    while (x < size.width) {
      canvas.drawLine(
        Offset(x, size.height / 2),
        Offset((x + 6).clamp(0, size.width), size.height / 2),
        p,
      );
      x += 11;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

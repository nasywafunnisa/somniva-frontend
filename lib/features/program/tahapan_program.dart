import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/store_program.dart';
import '../../shared/kartu_somniva.dart';

/// Kartu "Tahapan program" (web): 3 fase + kotak status program.
class TahapanProgram extends StatelessWidget {
  final StoreProgram store;
  const TahapanProgram({super.key, required this.store});

  static const List<List<Object>> _fase = [
    ['Fase 1 · Dasar', 1, 4],
    ['Fase 2 · Rutinitas', 5, 9],
    ['Fase 3 · Konsistensi', 10, 14],
  ];

  /// Kemajuan fase 0..1: hari lewat dihitung penuh, hari ini sesuai centang.
  double _kemajuan(int awal, int akhir) {
    double total = 0;
    for (var h = awal; h <= akhir; h++) {
      if (h < store.hariAktif) {
        total += 1;
      } else if (h == store.hariAktif) {
        total += [0, 1, 2].where((t) => store.dicentang(h, t)).length / 3;
      }
    }
    return total / (akhir - awal + 1);
  }

  @override
  Widget build(BuildContext context) {
    final selesaiSemua = store.jumlahSelesai >= StoreProgram.total;
    return KartuSomniva(
      radius: 28,
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Tahapan program',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: AppColors.hijauGelap,
            ),
          ),
          const SizedBox(height: 14),
          for (final f in _fase) ...[
            _baris(f[0] as String, f[1] as int, f[2] as int),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 4),
          CustomPaint(
            painter: _KotakPutus(),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    selesaiSemua ? 'PROGRAM SELESAI' : 'FOKUS HARI INI',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      color: AppColors.hijauSedang,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    selesaiSemua
                        ? 'Selamat, ${StoreProgram.total} hari sudah kamu lewati!'
                        : 'Hari ${store.hariAktif} · ${store.judulHariIni}',
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                      color: AppColors.hijauGelap,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _baris(String judul, int awal, int akhir) {
    final k = _kemajuan(awal, akhir);
    final selesai = k >= 0.999;
    final mulai = k > 0;

    Widget lingkar;
    if (selesai) {
      lingkar = Container(
        width: 40,
        height: 40,
        decoration: const BoxDecoration(
          color: AppColors.hijauTua,
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.check_rounded, size: 22, color: Colors.white),
      );
    } else if (mulai) {
      lingkar = Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.hijauTua, width: 2),
        ),
        child: const Icon(Icons.circle, size: 10, color: AppColors.hijauTua),
      );
    } else {
      lingkar = Container(
        width: 40,
        height: 40,
        decoration: const BoxDecoration(
          color: AppColors.hijauPastel,
          shape: BoxShape.circle,
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 18, 14),
      decoration: BoxDecoration(
        color: AppColors.krim,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          lingkar,
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        judul,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.hijauGelap,
                        ),
                      ),
                    ),
                    Text(
                      'Hari $awal–$akhir',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: AppColors.teksSekunder,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: k.clamp(0.0, 1.0),
                    minHeight: 6,
                    backgroundColor: AppColors.hijauPastel,
                    valueColor:
                        const AlwaysStoppedAnimation(AppColors.hijauTua),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Bingkai putus-putus dengan sudut bulat.
class _KotakPutus extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = AppColors.titikMati
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    final rr = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(22),
    ).deflate(1);
    final path = Path()..addRRect(rr);
    for (final m in path.computeMetrics()) {
      double d = 0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, math.min(d + 7, m.length)), p);
        d += 12;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

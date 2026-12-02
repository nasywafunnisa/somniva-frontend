import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/artikel_tidur.dart';

/// Gambar ilustrasi artikel untuk WEB: jam, cangkir, tempat tidur,
/// lingkaran 4·7·8, dan lilin. Hanya memakai warna palet Somniva supaya
/// tetap jelas di mode gelap.
class IlustrasiArtikel extends StatelessWidget {
  final ArtikelTidur artikel;
  final double tinggi;
  final double radius;

  const IlustrasiArtikel({
    super.key,
    required this.artikel,
    required this.tinggi,
    this.radius = 22,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        height: tinggi,
        width: double.infinity,
        color: AppColors.hijauPastel,
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(painter: _LukisIlustrasi(artikel.id)),
            ),
          ],
        ),
      ),
    );
  }
}

class _LukisIlustrasi extends CustomPainter {
  final String id;
  _LukisIlustrasi(this.id);

  Paint _isi(Color c) => Paint()..color = c;

  Paint _garis(Color c, double tebal) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = tebal
    ..strokeCap = StrokeCap.round;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final c = Offset(w / 2, h / 2);
    final r = h * 0.27;

    // Lingkaran besar di belakang gambar.
    canvas.drawCircle(c, h * 0.39, _isi(AppColors.titikMati.withAlpha(0x70)));

    switch (id) {
      case 'jam-konsisten':
        _jam(canvas, c, r);
        break;
      case 'kafein':
        _cangkir(canvas, c, r);
        break;
      case 'kamar':
        _ranjang(canvas, c, r);
        break;
      case 'napas-478':
        _napas(canvas, c, h);
        break;
      default:
        _lilin(canvas, c, r);
    }
  }

  void _jam(Canvas canvas, Offset c, double r) {
    canvas.drawCircle(c, r, _isi(AppColors.krimTerang));
    canvas.drawCircle(c, r * 0.93, _garis(AppColors.hijauTua, r * 0.14));
    for (var k = 0; k < 4; k++) {
      final a = k * math.pi / 2;
      final arah = Offset(math.sin(a), -math.cos(a));
      canvas.drawLine(c + arah * (r * 0.58), c + arah * (r * 0.72),
          _garis(AppColors.hijauTua, r * 0.07));
    }
    canvas.drawLine(
        c, c + Offset(0, -r * 0.55), _garis(AppColors.hijauTua, r * 0.09));
    final a = 2 * math.pi / 3;
    canvas.drawLine(c, c + Offset(math.sin(a), -math.cos(a)) * (r * 0.5),
        _garis(AppColors.hijauSedang, r * 0.09));
    canvas.drawCircle(c, r * 0.07, _isi(AppColors.hijauTua));
  }

  void _cangkir(Canvas canvas, Offset c, double r) {
    final kiri = c.dx - r * 0.85;
    final kanan = c.dx + r * 0.65;
    final atas = c.dy - r * 0.1;
    final bawah = c.dy + r * 0.7;

    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(c.dx - r * 0.1, bawah + r * 0.04),
          width: r * 1.9,
          height: r * 0.18),
      _isi(AppColors.titikMati),
    );
    canvas.drawCircle(Offset(kanan - r * 0.02, atas + r * 0.4), r * 0.3,
        _garis(AppColors.hijauTua, r * 0.13));
    canvas.drawRRect(
      RRect.fromLTRBAndCorners(
        kiri,
        atas,
        kanan,
        bawah,
        bottomLeft: Radius.circular(r * 0.65),
        bottomRight: Radius.circular(r * 0.65),
        topLeft: const Radius.circular(4),
        topRight: const Radius.circular(4),
      ),
      _isi(AppColors.hijauTua),
    );
    canvas.drawRect(
        Rect.fromLTRB(kiri, atas + r * 0.18, kanan, atas + r * 0.32),
        _isi(AppColors.hijauSedang));

    // Uap.
    final y0 = atas - r * 0.25;
    for (final dx in const [-0.5, -0.1, 0.3]) {
      final x = c.dx + r * dx;
      final p = Path()
        ..moveTo(x, y0)
        ..cubicTo(x + r * 0.15, y0 - r * 0.2, x - r * 0.15, y0 - r * 0.35, x,
            y0 - r * 0.55);
      canvas.drawPath(p, _garis(AppColors.hijauSedang, r * 0.07));
    }
  }

  void _ranjang(Canvas canvas, Offset c, double r) {
    final x0 = c.dx - r * 1.05;
    final tinggiKepala = r * 1.5;
    // Papan kepala.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x0, c.dy - r * 0.75, r * 0.13, tinggiKepala),
        const Radius.circular(3),
      ),
      _isi(AppColors.hijauTua),
    );
    // Kasur.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x0 + r * 0.1, c.dy - r * 0.05, r * 2.0, r * 0.5),
        Radius.circular(r * 0.1),
      ),
      _isi(AppColors.hijauTua),
    );
    // Kaki.
    canvas.drawRect(
        Rect.fromLTWH(x0 + r * 1.9, c.dy + r * 0.45, r * 0.13, r * 0.25),
        _isi(AppColors.hijauTua));
    canvas.drawRect(Rect.fromLTWH(x0, c.dy + r * 0.45, r * 0.13, r * 0.25),
        _isi(AppColors.hijauTua));
    // Bantal.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x0 + r * 0.2, c.dy - r * 0.25, r * 0.6, r * 0.28),
        Radius.circular(r * 0.1),
      ),
      _isi(Colors.white),
    );
    // Selimut + garis.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x0 + r * 0.85, c.dy - r * 0.18, r * 1.2, r * 0.38),
        Radius.circular(r * 0.08),
      ),
      _isi(AppColors.hijauSedang),
    );
    canvas.drawRect(
        Rect.fromLTWH(x0 + r * 1.3, c.dy - r * 0.18, r * 0.12, r * 0.38),
        _isi(AppColors.hijauTua));
  }

  void _napas(Canvas canvas, Offset c, double h) {
    canvas.drawCircle(c, h * 0.28, _isi(AppColors.titikMati.withAlpha(0x90)));
    canvas.drawCircle(c, h * 0.18, _isi(AppColors.hijauTua));
    canvas.drawCircle(
        Offset(c.dx, c.dy - h * 0.28), 4, _isi(AppColors.hijauSedang));
    final tp = TextPainter(
      text: TextSpan(
        text: '4·7·8',
        style: TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontSize: h * 0.085,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, c - Offset(tp.width / 2, tp.height / 2));
  }

  void _lilin(Canvas canvas, Offset c, double r) {
    final lebar = r * 0.5;
    final atas = c.dy - r * 0.15;
    final bawah = c.dy + r * 0.75;
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(c.dx, bawah + r * 0.02),
          width: r * 1.3,
          height: r * 0.16),
      _isi(AppColors.titikMati),
    );
    canvas.drawRRect(
      RRect.fromLTRBAndCorners(
        c.dx - lebar / 2,
        atas,
        c.dx + lebar / 2,
        bawah,
        topLeft: Radius.circular(r * 0.08),
        topRight: Radius.circular(r * 0.08),
        bottomLeft: Radius.circular(r * 0.1),
        bottomRight: Radius.circular(r * 0.1),
      ),
      _isi(Colors.white),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(c.dx - lebar / 2, atas, lebar, r * 0.16),
        Radius.circular(r * 0.08),
      ),
      _isi(AppColors.titikMati),
    );
    canvas.drawLine(Offset(c.dx, atas), Offset(c.dx, atas - r * 0.12),
        _garis(AppColors.hijauTua, r * 0.05));
    // Api.
    final api = Path()
      ..moveTo(c.dx, atas - r * 0.62)
      ..cubicTo(c.dx + r * 0.2, atas - r * 0.4, c.dx + r * 0.18,
          atas - r * 0.12, c.dx, atas - r * 0.12)
      ..cubicTo(c.dx - r * 0.18, atas - r * 0.12, c.dx - r * 0.2,
          atas - r * 0.4, c.dx, atas - r * 0.62)
      ..close();
    canvas.drawPath(api, _isi(AppColors.hijauSedang));
  }

  @override
  bool shouldRepaint(covariant _LukisIlustrasi old) => old.id != id;
}

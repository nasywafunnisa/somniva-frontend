import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'splash_utilitas.dart';
import 'splash_warna.dart';

/// Latar: dua gumpalan cahaya yang bergeser sangat pelan.
class LatarSplashPainter extends CustomPainter {
  final AnimationController ulang;
  LatarSplashPainter(this.ulang) : super(repaint: ulang);

  void _cahaya(Canvas canvas, Offset pusat, double r, Color warna, int alpha) {
    final rect = Rect.fromCircle(center: pusat, radius: r);
    canvas.drawCircle(
      pusat,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [warna.withAlpha(alpha), warna.withAlpha(0)],
        ).createShader(rect),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final detik = detikBerjalan(ulang);
    final w = size.width;
    final h = size.height;

    final g1 = 20 * math.sin(2 * math.pi * detik / 12);
    final g2 = 20 * math.sin(2 * math.pi * detik / 14 + math.pi);
    _cahaya(canvas, Offset(w * 0.95 + g1, h * 0.06 - g1 * 0.5), w * 0.62,
        SplashWarna.hijauSangatMuda, 255);
    _cahaya(canvas, Offset(w * 0.05 + g2, h * 0.92 + g2 * 0.5), w * 0.9,
        SplashWarna.hijauMuda, 120);
  }

  @override
  bool shouldRepaint(covariant LatarSplashPainter old) => false;
}

/// Dua lapis bukit di dasar layar.
class BukitSplashPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Bukit belakang: lebih terang.
    final belakang = Path()
      ..moveTo(0, h * 0.42)
      ..cubicTo(w * 0.22, h * 0.10, w * 0.50, h * 0.62, w * 0.74, h * 0.34)
      ..cubicTo(w * 0.86, h * 0.20, w * 0.95, h * 0.30, w, h * 0.26)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(belakang, Paint()..color = SplashWarna.hijauSangatMuda);

    // Bukit depan: sedikit lebih gelap, tempat catatan kaki berada.
    final depan = Path()
      ..moveTo(0, h * 0.66)
      ..cubicTo(w * 0.25, h * 0.38, w * 0.55, h * 0.92, w * 0.80, h * 0.58)
      ..cubicTo(w * 0.90, h * 0.46, w * 0.96, h * 0.54, w, h * 0.50)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(depan, Paint()..color = SplashWarna.hijauMuda);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

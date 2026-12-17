import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'splash_utilitas.dart';
import 'splash_warna.dart';

/// Blok logo: cincin tipis, orbit, bulan melayang, tiga titik dan satu kilau.
class LogoBlokSplashPainter extends CustomPainter {
  final AnimationController ulang;

  /// Diameter lingkaran luar logo.
  final double ukuran;
  LogoBlokSplashPainter(this.ulang, this.ukuran) : super(repaint: ulang);

  /// Jumlah potongan garis pada orbit putus-putus.
  static const int _potonganOrbit = 80;

  /// Tiga titik kecil yang mengorbit logo. Tiap baris:
  /// [jari-jari (x ukuran), ukuran titik (x ukuran), keburaman 0..1,
  ///  periode detik (negatif = berlawanan arah jarum jam), sudut awal (derajat)].
  static const List<List<double>> _orbit = [
    [0.58, 0.016, 0.90, 60, 152],
    [0.62, 0.012, 0.70, -80, -98],
    [0.66, 0.014, 0.50, 100, -60],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final detik = detikBerjalan(ulang);
    final pusat = Offset(size.width / 2, size.width / 2);

    _cincin(canvas, pusat, detik);
    _orbitPutus(canvas, pusat, detik);
    _titikOrbit(canvas, pusat, detik);
    _kilauOrbit(canvas, pusat, detik);
    _logo(canvas, pusat, detik);
  }

  /// Cincin luar yang samar (diam) dan dua cincin yang berdenyut keluar
  /// dari logo, pelan (siklus 6 detik).
  void _cincin(Canvas canvas, Offset pusat, double detik) {
    canvas.drawCircle(pusat, ukuran * 0.66, garisSage(34, 1));
    for (var i = 0; i < 2; i++) {
      final p = modulo(detik - i * 3.0, 6) / 6;
      canvas.drawCircle(
        pusat,
        ukuran * (0.52 + 0.14 * p),
        garisSage(((1 - p) * 40).round(), 1.2),
      );
    }
  }

  /// Orbit putus-putus yang berputar sangat pelan.
  void _orbitPutus(Canvas canvas, Offset pusat, double detik) {
    final putar = 2 * math.pi * detik / 90;
    final kuas = garisSage(90, 1);
    final rect = Rect.fromCircle(center: pusat, radius: ukuran * 0.58);
    for (var k = 0; k < _potonganOrbit; k++) {
      canvas.drawArc(
        rect,
        putar + k * 2 * math.pi / _potonganOrbit,
        math.pi / _potonganOrbit,
        false,
        kuas,
      );
    }
  }

  /// Tiga titik kecil yang mengorbit.
  void _titikOrbit(Canvas canvas, Offset pusat, double detik) {
    for (final o in _orbit) {
      final sudut = o[4] * math.pi / 180 + 2 * math.pi * detik / o[3];
      final p =
          pusat + Offset(math.cos(sudut), math.sin(sudut)) * (ukuran * o[0]);
      canvas.drawCircle(
        p,
        ukuran * o[1],
        Paint()..color = SplashWarna.sage.withAlpha((o[2] * 255).round()),
      );
    }
  }

  /// Satu kilau yang mengorbit lambat dan berkedip pelan.
  void _kilauOrbit(Canvas canvas, Offset pusat, double detik) {
    final sudut = -139 * math.pi / 180 + 2 * math.pi * detik / 140;
    final p = pusat + Offset(math.cos(sudut), math.sin(sudut)) * (ukuran * 0.66);
    final kedip = napas(detik, 4);
    _kilau(canvas, p, ukuran * 0.03 * (0.85 + 0.3 * kedip), 0.25 + 0.5 * kedip);
  }

  /// Bintang empat sudut (kilau) berpusat di [p] dengan jari-jari [r].
  void _kilau(Canvas canvas, Offset p, double r, double alpha) {
    final dalam = r * 0.28;
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final sudut = -math.pi / 2 + i * math.pi / 4;
      final jari = i.isEven ? r : dalam;
      final titik = p + Offset(math.cos(sudut), math.sin(sudut)) * jari;
      if (i == 0) {
        path.moveTo(titik.dx, titik.dy);
      } else {
        path.lineTo(titik.dx, titik.dy);
      }
    }
    path.close();
    canvas.drawPath(
      path,
      Paint()
        ..color = SplashWarna.sage.withAlpha((alpha * 255).round().clamp(0, 255)),
    );
  }

  /// Logo melayang naik-turun (±3 px, siklus 6 detik): dua lingkaran, bulan
  /// sabit yang sedikit miring, dan dua titik bintang.
  void _logo(Canvas canvas, Offset pusat, double detik) {
    final dy = -3 * math.sin(2 * math.pi * detik / 6);
    final miring = (2 * math.pi / 180) * math.sin(2 * math.pi * detik / 7);

    canvas.save();
    canvas.translate(0, dy);
    canvas.drawCircle(
        pusat, ukuran / 2, Paint()..color = SplashWarna.hijauSangatMuda);
    canvas.drawCircle(
        pusat, ukuran * 0.37, Paint()..color = SplashWarna.hijauMuda);

    canvas.save();
    canvas.translate(pusat.dx, pusat.dy);
    canvas.rotate(miring);
    canvas.translate(-pusat.dx, -pusat.dy);
    canvas.drawPath(
        bulanSabit(pusat, ukuran * 0.245), Paint()..color = SplashWarna.sage);
    canvas.restore();

    final bintang = Paint()..color = SplashWarna.sage;
    canvas.drawCircle(
        pusat + Offset(-ukuran * 0.22, -ukuran * 0.216), ukuran * 0.022, bintang);
    canvas.drawCircle(
        pusat + Offset(ukuran * 0.27, ukuran * 0.185), ukuran * 0.016, bintang);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant LogoBlokSplashPainter old) =>
      old.ukuran != ukuran;
}

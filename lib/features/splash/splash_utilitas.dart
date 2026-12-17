import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'splash_warna.dart';

/// Panjang satu putaran pengendali berulang (detik). Nilai pengendali 0..1
/// dikalikan angka ini menjadi "detik berjalan" untuk semua painter.
const int siklusUlangDetik = 3600;

/// Detik berjalan dari pengendali berulang.
double detikBerjalan(AnimationController c) => c.value * siklusUlangDetik;

/// Sisa pembagian yang selalu positif (beda dengan operator % untuk negatif).
double modulo(double a, double b) => a - b * (a / b).floorToDouble();

/// Gelombang naik-turun lembut 0..1.
double napas(double detik, double periode, [double fase = 0]) =>
    0.5 + 0.5 * math.sin(2 * math.pi * (detik / periode + fase));

/// Kuas garis tipis berwarna sage dengan keburaman [alpha] (0..255).
Paint garisSage(int alpha, double tebal) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = tebal
  ..color = SplashWarna.sage.withAlpha(alpha.clamp(0, 255));

/// Bulan sabit tipis: lingkaran besar dikurangi lingkaran pemotong yang
/// digeser ke kanan atas.
Path bulanSabit(Offset pusat, double r) {
  final besar = Path()..addOval(Rect.fromCircle(center: pusat, radius: r));
  final potong = Path()
    ..addOval(Rect.fromCircle(
      center: pusat.translate(r * 0.34, -r * 0.17),
      radius: r * 0.88,
    ));
  return Path.combine(PathOperation.difference, besar, potong);
}

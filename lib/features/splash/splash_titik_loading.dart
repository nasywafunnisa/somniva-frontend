import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'splash_utilitas.dart';
import 'splash_warna.dart';

const int _jumlahTitik = 3;
const double _periodeDetik = 1.3;
const double _jedaAntarTitik = 0.18;
const double _tinggiLompat = 7;

/// Tiga titik yang naik-turun bergantian sebagai penanda memuat.
class TitikLoadingSplash extends StatelessWidget {
  final AnimationController ulang;
  const TitikLoadingSplash(this.ulang, {super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ulang,
      builder: (context, _) {
        final detik = detikBerjalan(ulang);
        return SizedBox(
          height: 22,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < _jumlahTitik; i++) _titik(detik, i),
            ],
          ),
        );
      },
    );
  }

  Widget _titik(double detik, int indeks) {
    final v = math.sin(
      2 * math.pi * ((detik - indeks * _jedaAntarTitik) / _periodeDetik),
    );
    final naik = v > 0 ? v * _tinggiLompat : 0.0;
    // Titik yang sedang naik tampil lebih pekat.
    final pekat = 0.55 + 0.45 * (v > 0 ? v : 0.0);
    return Container(
      width: 7,
      height: 7,
      margin: EdgeInsets.fromLTRB(4, 0, 4, naik),
      decoration: BoxDecoration(
        color: SplashWarna.sage.withAlpha((pekat * 255).round()),
        shape: BoxShape.circle,
      ),
    );
  }
}

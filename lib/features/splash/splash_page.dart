import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../onboarding/onboarding_page.dart';
import 'splash_latar_painter.dart';
import 'splash_logo_painter.dart';
import 'splash_titik_loading.dart';
import 'splash_utilitas.dart';
import 'splash_warna.dart';

/// Layar pembuka yang tenang: logo bulan, nama, tagline, lalu pindah ke
/// Onboarding. Gerakannya sengaja sedikit dan lambat (logo melayang, cincin
/// berdenyut seperti napas, tiga titik mengorbit) supaya terasa seperti
/// aplikasi kesehatan, bukan hiburan.
///
/// Semua digambar dengan kode (tanpa file gambar atau paket tambahan).
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
  /// Lama animasi masuk (detik). Semua Interval di bawah memakai skala ini.
  static const double _durMasuk = 1.6;

  /// Berapa lama splash tampil sebelum pindah ke Onboarding.
  static const Duration _lamaTampil = Duration(milliseconds: 3000);

  static const Duration _lamaTransisi = Duration(milliseconds: 500);
  static const double _lebarIsiMaks = 460;
  static const double _tinggiBukit = 130;

  late final AnimationController _masuk;
  late final AnimationController _ulang;
  late final Animation<double> _logo;
  late final Animation<double> _logoSkala;
  late final Animation<double> _nama;
  late final Animation<double> _tagline;
  late final Animation<double> _garis;
  late final Animation<double> _titik;
  late final Animation<double> _catatan;
  Timer? _timer;

  /// Animasi yang berjalan dari detik [a] sampai [b] dari animasi masuk.
  Animation<double> _iv(double a, double b, Curve c) => CurvedAnimation(
        parent: _masuk,
        curve: Interval(a / _durMasuk, b / _durMasuk, curve: c),
      );

  @override
  void initState() {
    super.initState();
    _masuk = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: (_durMasuk * 1000).round()),
    )..forward();

    // Pengendali gerakan yang terus berulang. Nilainya dipakai sebagai
    // "detik berjalan" oleh semua painter (lihat detikBerjalan).
    _ulang = AnimationController(
      vsync: this,
      duration: const Duration(seconds: siklusUlangDetik),
    )..repeat();

    _logo = _iv(0, 0.9, Curves.easeOut);
    _logoSkala = Tween<double>(begin: 0.85, end: 1).animate(
      _iv(0, 0.9, Curves.easeOutCubic),
    );
    _nama = _iv(0.4, 1.1, Curves.easeOutCubic);
    _tagline = _iv(0.6, 1.3, Curves.easeOutCubic);
    _garis = _iv(0.8, 1.3, Curves.easeOut);
    _titik = _iv(1.0, 1.5, Curves.easeOut);
    _catatan = _iv(1.1, 1.6, Curves.easeOut);

    _timer = Timer(_lamaTampil, _lanjut);
  }

  /// Pindah ke Onboarding dengan transisi memudar.
  void _lanjut() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: _lamaTransisi,
        pageBuilder: (_, __, ___) => const OnboardingPage(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _masuk.dispose();
    _ulang.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SplashWarna.krem,
      body: LayoutBuilder(
        builder: (context, box) {
          final lebarIsi = math.min(box.maxWidth, _lebarIsiMaks);
          return Stack(
            children: [
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(painter: LatarSplashPainter(_ulang)),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: _tinggiBukit,
                child: RepaintBoundary(
                  child: CustomPaint(painter: BukitSplashPainter()),
                ),
              ),
              SafeArea(
                child: Center(
                  child: SizedBox(
                    width: lebarIsi,
                    child: _susunan(lebarIsi, box.maxHeight),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Susunan vertikal: identitas di tengah, titik loading, lalu catatan kaki.
  Widget _susunan(double lebarIsi, double tinggiLayar) {
    // Logo sekitar 56% lebar layar, dibatasi tinggi layar supaya semua
    // bagian tetap muat.
    final ukuranLogo =
        math.min(lebarIsi * 0.56, tinggiLayar * 0.26).clamp(130.0, 250.0);
    final ukuranNama = (lebarIsi * 0.13).clamp(40.0, 54.0);

    return Column(
      children: [
        Expanded(
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: _identitas(ukuranLogo, ukuranNama),
            ),
          ),
        ),
        _memudar(_titik, TitikLoadingSplash(_ulang)),
        const SizedBox(height: 40),
        _memudar(_catatan, _catatanKaki()),
        const SizedBox(height: 28),
      ],
    );
  }

  /// Logo, nama, tagline, dan garis pendek di bawahnya.
  Widget _identitas(double ukuranLogo, double ukuranNama) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _blokLogo(ukuranLogo),
        const SizedBox(height: 6),
        _muncul(
          _nama,
          Text(
            'Somniva',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: ukuranNama,
              fontWeight: FontWeight.w800,
              color: SplashWarna.hijauTuaGelap,
              letterSpacing: -1.2,
              height: 1.1,
            ),
          ),
        ),
        const SizedBox(height: 10),
        _muncul(
          _tagline,
          const Text(
            'Tidur lebih tenang, pagi lebih ringan',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: SplashWarna.hijauKeabuan,
            ),
          ),
        ),
        const SizedBox(height: 16),
        _garisPendek(),
      ],
    );
  }

  Widget _blokLogo(double ukuranLogo) {
    final blok = ukuranLogo * 1.4;
    return AnimatedBuilder(
      animation: _masuk,
      builder: (context, child) => Opacity(
        opacity: _logo.value.clamp(0.0, 1.0),
        child: Transform.scale(scale: _logoSkala.value, child: child),
      ),
      child: SizedBox(
        width: blok,
        height: blok,
        child: RepaintBoundary(
          child: CustomPaint(
            painter: LogoBlokSplashPainter(_ulang, ukuranLogo),
          ),
        ),
      ),
    );
  }

  /// Garis pendek yang memanjang saat splash muncul.
  Widget _garisPendek() {
    return AnimatedBuilder(
      animation: _garis,
      builder: (context, _) => Container(
        width: 44 * _garis.value,
        height: 2,
        decoration: BoxDecoration(
          color: SplashWarna.sage.withAlpha(150),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  Widget _catatanKaki() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 24),
      child: Text(
        'Indikator edukatif, bukan diagnosis medis',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          color: SplashWarna.hijauKeabuan,
        ),
      ),
    );
  }

  /// Memunculkan [anak] dengan memudar sambil naik [naik] piksel.
  Widget _muncul(Animation<double> a, Widget anak, {double naik = 12}) {
    return AnimatedBuilder(
      animation: a,
      builder: (context, child) => Opacity(
        opacity: a.value.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, (1 - a.value) * naik),
          child: child,
        ),
      ),
      child: anak,
    );
  }

  /// Memunculkan [anak] dengan memudar saja, tanpa bergeser.
  Widget _memudar(Animation<double> a, Widget anak) {
    return AnimatedBuilder(
      animation: a,
      builder: (context, child) =>
          Opacity(opacity: a.value.clamp(0.0, 1.0), child: child),
      child: anak,
    );
  }
}

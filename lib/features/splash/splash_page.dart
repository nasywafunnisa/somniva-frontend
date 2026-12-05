import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../onboarding/onboarding_page.dart';

// Palet splash. Hijau sage + krem, tanpa warna lain.
const Color _krem = Color(0xFFF4F0E8);
const Color _hijauSangatMuda = Color(0xFFE5EBDF);
const Color _hijauMuda = Color(0xFFDBE1D3);
const Color _sage = Color(0xFF78856B);
const Color _hijauKeabuan = Color(0xFF5F6B58);
const Color _hijauTuaGelap = Color(0xFF2A3A28);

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
    // "detik berjalan" oleh semua painter (lihat _detik).
    _ulang = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3600),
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
        transitionDuration: const Duration(milliseconds: 500),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _krem,
      body: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth;
          final h = box.maxHeight;
          final lebarIsi = math.min(w, 460.0);

          // Logo sekitar 56% lebar layar, dibatasi tinggi layar supaya
          // semua bagian tetap muat.
          final ukuranLogo =
              math.min(lebarIsi * 0.56, h * 0.26).clamp(130.0, 250.0);
          final blok = ukuranLogo * 1.4;
          final ukuranNama = (lebarIsi * 0.13).clamp(40.0, 54.0);

          return Stack(
            children: [
              // Dua gumpalan cahaya lembut di latar.
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(painter: _LatarPainter(_ulang)),
                ),
              ),
              // Bukit di dasar layar.
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 130,
                child: RepaintBoundary(
                  child: CustomPaint(painter: _BukitPainter()),
                ),
              ),
              SafeArea(
                child: Center(
                  child: SizedBox(
                    width: lebarIsi,
                    child: Column(
                      children: [
                        Expanded(
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AnimatedBuilder(
                                    animation: _masuk,
                                    builder: (context, child) => Opacity(
                                      opacity: _logo.value.clamp(0.0, 1.0),
                                      child: Transform.scale(
                                        scale: _logoSkala.value,
                                        child: child,
                                      ),
                                    ),
                                    child: SizedBox(
                                      width: blok,
                                      height: blok,
                                      child: RepaintBoundary(
                                        child: CustomPaint(
                                          painter: _LogoBlokPainter(
                                              _ulang, ukuranLogo),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  _muncul(
                                    _nama,
                                    Text(
                                      'Somniva',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: ukuranNama,
                                        fontWeight: FontWeight.w800,
                                        color: _hijauTuaGelap,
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
                                        color: _hijauKeabuan,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  AnimatedBuilder(
                                    animation: _garis,
                                    builder: (context, _) => Container(
                                      width: 44 * _garis.value,
                                      height: 2,
                                      decoration: BoxDecoration(
                                        color: _sage.withAlpha(150),
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        AnimatedBuilder(
                          animation: _titik,
                          builder: (context, child) => Opacity(
                            opacity: _titik.value.clamp(0.0, 1.0),
                            child: child,
                          ),
                          child: _TitikLoading(_ulang),
                        ),
                        const SizedBox(height: 40),
                        AnimatedBuilder(
                          animation: _catatan,
                          builder: (context, child) => Opacity(
                            opacity: _catatan.value.clamp(0.0, 1.0),
                            child: child,
                          ),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 24),
                            child: Text(
                              'Indikator edukatif, bukan diagnosis medis',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: _hijauKeabuan,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// =============================================================================
// Utilitas waktu dan gambar
// =============================================================================

/// Detik berjalan dari pengendali berulang (nilai 0..1 dari 3600 detik).
double _detik(AnimationController c) => c.value * 3600;

double _mod(double a, double b) => a - b * (a / b).floorToDouble();

/// Gelombang naik-turun lembut 0..1.
double _napas(double sec, double periode, [double fase = 0]) =>
    0.5 + 0.5 * math.sin(2 * math.pi * (sec / periode + fase));

/// Kuas garis tipis berwarna sage dengan keburaman [alpha] (0..255).
Paint _garisSage(int alpha, double tebal) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = tebal
  ..color = _sage.withAlpha(alpha.clamp(0, 255));

/// Bulan sabit tipis: lingkaran besar dikurangi lingkaran pemotong yang
/// digeser ke kanan atas.
Path _bulanSabit(Offset pusat, double r) {
  final besar = Path()..addOval(Rect.fromCircle(center: pusat, radius: r));
  final potong = Path()
    ..addOval(Rect.fromCircle(
      center: pusat.translate(r * 0.34, -r * 0.17),
      radius: r * 0.88,
    ));
  return Path.combine(PathOperation.difference, besar, potong);
}

// =============================================================================
// Tiga titik loading
// =============================================================================

class _TitikLoading extends StatelessWidget {
  final AnimationController ulang;
  const _TitikLoading(this.ulang);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ulang,
      builder: (context, _) {
        final sec = _detik(ulang);
        return SizedBox(
          height: 22,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < 3; i++)
                Builder(builder: (context) {
                  final v = math.sin(2 * math.pi * ((sec - i * 0.18) / 1.3));
                  final naik = v > 0 ? v * 7 : 0.0;
                  // Titik yang sedang naik tampil lebih pekat.
                  final pekat = 0.55 + 0.45 * (v > 0 ? v : 0.0);
                  return Container(
                    width: 7,
                    height: 7,
                    margin: EdgeInsets.fromLTRB(4, 0, 4, naik),
                    decoration: BoxDecoration(
                      color: _sage.withAlpha((pekat * 255).round()),
                      shape: BoxShape.circle,
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }
}

// =============================================================================
// Latar: dua gumpalan cahaya yang bergeser sangat pelan
// =============================================================================

class _LatarPainter extends CustomPainter {
  final AnimationController ulang;
  _LatarPainter(this.ulang) : super(repaint: ulang);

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
    final sec = _detik(ulang);
    final w = size.width;
    final h = size.height;

    final g1 = 20 * math.sin(2 * math.pi * sec / 12);
    final g2 = 20 * math.sin(2 * math.pi * sec / 14 + math.pi);
    _cahaya(canvas, Offset(w * 0.95 + g1, h * 0.06 - g1 * 0.5), w * 0.62,
        _hijauSangatMuda, 255);
    _cahaya(canvas, Offset(w * 0.05 + g2, h * 0.92 + g2 * 0.5), w * 0.9,
        _hijauMuda, 120);
  }

  @override
  bool shouldRepaint(covariant _LatarPainter old) => false;
}

// =============================================================================
// Bukit di dasar layar
// =============================================================================

class _BukitPainter extends CustomPainter {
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
    canvas.drawPath(belakang, Paint()..color = _hijauSangatMuda);

    // Bukit depan: sedikit lebih gelap, tempat catatan kaki berada.
    final depan = Path()
      ..moveTo(0, h * 0.66)
      ..cubicTo(w * 0.25, h * 0.38, w * 0.55, h * 0.92, w * 0.80, h * 0.58)
      ..cubicTo(w * 0.90, h * 0.46, w * 0.96, h * 0.54, w, h * 0.50)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(depan, Paint()..color = _hijauMuda);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// =============================================================================
// Blok logo: cincin tipis, orbit, bulan melayang, tiga titik dan satu kilau
// =============================================================================

class _LogoBlokPainter extends CustomPainter {
  final AnimationController ulang;
  final double ukuran; // diameter lingkaran luar logo (L)
  _LogoBlokPainter(this.ulang, this.ukuran) : super(repaint: ulang);

  /// Tiga titik kecil yang mengorbit logo. Tiap baris:
  /// [jari-jari (x L), ukuran titik (x L), keburaman 0..1,
  ///  periode detik (negatif = berlawanan arah jarum jam), sudut awal (derajat)].
  static const List<List<double>> _orbit = [
    [0.58, 0.016, 0.90, 60, 152],
    [0.62, 0.012, 0.70, -80, -98],
    [0.66, 0.014, 0.50, 100, -60],
  ];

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
      Paint()..color = _sage.withAlpha((alpha * 255).round().clamp(0, 255)),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final sec = _detik(ulang);
    final s = size.width;
    final pusat = Offset(s / 2, s / 2);
    final L = ukuran;

    // --- Cincin luar yang samar (diam) ---
    canvas.drawCircle(pusat, L * 0.66, _garisSage(34, 1));

    // --- Dua cincin berdenyut keluar dari logo, pelan (siklus 6 dtk) ---
    for (var i = 0; i < 2; i++) {
      final p = _mod(sec - i * 3.0, 6) / 6;
      canvas.drawCircle(
        pusat,
        L * (0.52 + 0.14 * p),
        _garisSage(((1 - p) * 40).round(), 1.2),
      );
    }

    // --- Orbit putus-putus yang berputar sangat pelan ---
    final putar = 2 * math.pi * sec / 90;
    const n = 80;
    final cOrbit = _garisSage(90, 1);
    final rect = Rect.fromCircle(center: pusat, radius: L * 0.58);
    for (var k = 0; k < n; k++) {
      canvas.drawArc(
          rect, putar + k * 2 * math.pi / n, math.pi / n, false, cOrbit);
    }

    // --- Tiga titik kecil yang mengorbit ---
    for (final o in _orbit) {
      final sudut = o[4] * math.pi / 180 + 2 * math.pi * sec / o[3];
      final p = pusat + Offset(math.cos(sudut), math.sin(sudut)) * (L * o[0]);
      canvas.drawCircle(
        p,
        L * o[1],
        Paint()..color = _sage.withAlpha((o[2] * 255).round()),
      );
    }

    // --- Satu kilau yang mengorbit lambat dan berkedip pelan ---
    final sudutKilau = -139 * math.pi / 180 + 2 * math.pi * sec / 140;
    final pKilau =
        pusat + Offset(math.cos(sudutKilau), math.sin(sudutKilau)) * (L * 0.66);
    final kedip = _napas(sec, 4);
    _kilau(canvas, pKilau, L * 0.03 * (0.85 + 0.3 * kedip), 0.25 + 0.5 * kedip);

    // --- Logo melayang naik-turun (+-3 px, siklus 6 dtk) ---
    final dy = -3 * math.sin(2 * math.pi * sec / 6);
    final tilt = (2 * math.pi / 180) * math.sin(2 * math.pi * sec / 7);

    canvas.save();
    canvas.translate(0, dy);
    canvas.drawCircle(pusat, L / 2, Paint()..color = _hijauSangatMuda);
    canvas.drawCircle(pusat, L * 0.37, Paint()..color = _hijauMuda);

    canvas.save();
    canvas.translate(pusat.dx, pusat.dy);
    canvas.rotate(tilt);
    canvas.translate(-pusat.dx, -pusat.dy);
    canvas.drawPath(_bulanSabit(pusat, L * 0.245), Paint()..color = _sage);
    canvas.restore();

    final titik = Paint()..color = _sage;
    canvas.drawCircle(pusat + Offset(-L * 0.22, -L * 0.216), L * 0.022, titik);
    canvas.drawCircle(pusat + Offset(L * 0.27, L * 0.185), L * 0.016, titik);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LogoBlokPainter old) => old.ukuran != ukuran;
}

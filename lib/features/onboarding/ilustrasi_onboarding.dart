import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/app_colors.dart';

/// Ilustrasi halaman onboarding. [halaman] 0, 1, atau 2.
///
/// Latarnya gradien hijau lembut dengan cincin tipis dan bukit samar.
/// Di tengahnya satu kartu "pratinjau" yang meniru isi aplikasi sebenarnya
/// (grafik tidur, Sleep Score, Program 14 Hari), jadi pengguna melihat apa
/// yang akan mereka dapatkan. Gerakannya sedikit: kartu naik pelan saat muncul,
/// isinya tergambar, lalu melayang sangat pelan.
class IlustrasiOnboarding extends StatefulWidget {
  final int halaman;
  const IlustrasiOnboarding({super.key, required this.halaman});

  @override
  State<IlustrasiOnboarding> createState() => _IlustrasiOnboardingState();
}

class _IlustrasiOnboardingState extends State<IlustrasiOnboarding>
    with TickerProviderStateMixin {
  late final AnimationController _masuk;
  late final AnimationController _ulang;

  @override
  void initState() {
    super.initState();
    _masuk = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..forward();
    _ulang = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3600),
    )..repeat();
  }

  @override
  void dispose() {
    _masuk.dispose();
    _ulang.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(32),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.hijauPastel, AppColors.hijauMuda],
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(child: CustomPaint(painter: _LatarPainter())),
            LayoutBuilder(
              builder: (context, box) {
                final lebarKartu = math.min(box.maxWidth * 0.82, 310.0);
                return AnimatedBuilder(
                  animation: Listenable.merge([_masuk, _ulang]),
                  builder: (context, _) {
                    final t = Curves.easeOutCubic.transform(_masuk.value);
                    // Melayang +-3 px, siklus 6 detik.
                    final dy = 3 * math.sin(2 * math.pi * _ulang.value * 600);
                    return Center(
                      child: Opacity(
                        opacity: t.clamp(0.0, 1.0),
                        child: Transform.translate(
                          offset: Offset(0, (1 - t) * 18 + dy),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: SizedBox(
                              width: lebarKartu,
                              child: _kartu(t),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Isi kartu sesuai halaman. [t] adalah kemajuan animasi masuk (0..1).
  Widget _kartu(double t) {
    switch (widget.halaman) {
      case 0:
        return _bungkus(_isiGrafik(t));
      case 1:
        return _bungkus(_isiSkor(t));
      default:
        return _bungkus(_isiProgram(t));
    }
  }

  /// Kartu putih dengan tepi tipis dan bayangan lembut.
  Widget _bungkus(Widget isi) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFEFEADC)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F2F3A2B),
            blurRadius: 28,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: isi,
    );
  }

  static const TextStyle _gayaKecil = TextStyle(
    fontSize: 12.5,
    fontWeight: FontWeight.w500,
    color: AppColors.teksSekunder,
  );

  // ---------------------------------------------------------------------------
  // Halaman 1: grafik tidur 7 hari
  // ---------------------------------------------------------------------------

  Widget _isiGrafik(double t) {
    const hari = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Rata-rata tidur 7 hari', style: _gayaKecil),
                  SizedBox(height: 2),
                  Text(
                    '7j 20m',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                      color: AppColors.hijauGelap,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                color: AppColors.hijauMuda,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.dark_mode_outlined,
                size: 20,
                color: AppColors.hijauTua,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 84,
          width: double.infinity,
          child: CustomPaint(painter: _KurvaPainter(t)),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final h in hari)
              Text(
                h,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.teksSekunder,
                ),
              ),
          ],
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Halaman 2: Sleep Score
  // ---------------------------------------------------------------------------

  Widget _isiSkor(double t) {
    return Row(
      children: [
        SizedBox(
          width: 86,
          height: 86,
          child: CustomPaint(
            painter: _CincinPainter(nilai: 0.82, progres: t),
            child: const Center(
              child: Text(
                '82',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: AppColors.hijauGelap,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Sleep Score', style: _gayaKecil),
              const SizedBox(height: 2),
              const Text(
                'Baik',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                  color: AppColors.hijauGelap,
                ),
              ),
              const SizedBox(height: 12),
              _barisKecil('Sleep Debt', '1j 20m'),
              const SizedBox(height: 6),
              _barisKecil('Konsistensi', '88%'),
            ],
          ),
        ),
      ],
    );
  }

  /// Satu baris keterangan kecil. Label boleh menyusut kalau tempatnya sempit,
  /// nilainya tetap utuh di kanan.
  Widget _barisKecil(String label, String nilai) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _gayaKecil,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          nilai,
          maxLines: 1,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: AppColors.hijauGelap,
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Halaman 3: Program 14 Hari
  // ---------------------------------------------------------------------------

  Widget _isiProgram(double t) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Program 14 Hari',
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
                color: AppColors.hijauGelap,
              ),
            ),
            Text('Hari 5 dari 14', style: _gayaKecil),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: 5 / 14 * t,
            minHeight: 8,
            backgroundColor: AppColors.hijauMuda,
            valueColor: const AlwaysStoppedAnimation(AppColors.hijauSedang),
          ),
        ),
        const SizedBox(height: 14),
        _barisHari(0, t),
        const SizedBox(height: 10),
        _barisHari(7, t),
        const SizedBox(height: 12),
        const Text('Hari ini: jeda sebelum tidur', style: _gayaKecil),
      ],
    );
  }

  /// Tujuh lingkaran hari berurutan mulai dari indeks [awal] (0 atau 7).
  /// Empat hari pertama selesai, hari ke-5 adalah hari ini.
  Widget _barisHari(int awal, double t) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (var i = awal; i < awal + 7; i++)
          Opacity(
            opacity: ((t * 16) - i).clamp(0.0, 1.0),
            child: _lingkaranHari(i),
          ),
      ],
    );
  }

  Widget _lingkaranHari(int i) {
    const ukuran = 28.0;
    if (i < 4) {
      return Container(
        width: ukuran,
        height: ukuran,
        decoration: const BoxDecoration(
          color: AppColors.hijauTua,
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.check_rounded, size: 16, color: Colors.white),
      );
    }
    if (i == 4) {
      return Container(
        width: ukuran,
        height: ukuran,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.hijauSedang, width: 2),
        ),
        child: const Text(
          '5',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: AppColors.hijauTua,
          ),
        ),
      );
    }
    return Container(
      width: ukuran,
      height: ukuran,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.hijauMuda,
        shape: BoxShape.circle,
      ),
      child: Text(
        '${i + 1}',
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.teksSekunder,
        ),
      ),
    );
  }
}

// =============================================================================
// Latar: sorotan lembut, cincin tipis, titik, dan bukit samar
// =============================================================================

class _LatarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final u = math.min(w, h);
    final c = Offset(w / 2, h * 0.46);

    // Sorotan putih lembut di belakang kartu.
    final sorot = Rect.fromCircle(center: c, radius: u * 0.62);
    canvas.drawCircle(
      c,
      u * 0.62,
      Paint()
        ..shader = RadialGradient(
          colors: [Colors.white.withAlpha(120), Colors.white.withAlpha(0)],
        ).createShader(sorot),
    );

    // Cincin konsentris tipis.
    final garis = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = AppColors.hijauSedang.withAlpha(34);
    for (final r in const [0.34, 0.46, 0.58]) {
      canvas.drawCircle(c, u * r, garis);
    }

    // Tiga titik kecil di cincin.
    final titik = Paint()..color = AppColors.hijauSedang.withAlpha(130);
    const penanda = [
      [-40.0, 0.46, 3.0],
      [200.0, 0.58, 2.5],
      [110.0, 0.34, 2.5],
    ];
    for (final p in penanda) {
      final a = p[0] * math.pi / 180;
      canvas.drawCircle(
        c + Offset(math.cos(a), math.sin(a)) * (u * p[1]),
        p[2],
        titik,
      );
    }

    // Dua bukit samar di dasar.
    final belakang = Path()
      ..moveTo(0, h * 0.84)
      ..cubicTo(w * 0.25, h * 0.74, w * 0.55, h * 0.92, w, h * 0.80)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      belakang,
      Paint()..color = AppColors.krimTerang.withAlpha(90),
    );
    final depan = Path()
      ..moveTo(0, h * 0.92)
      ..cubicTo(w * 0.30, h * 0.84, w * 0.60, h * 1.0, w, h * 0.90)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      depan,
      Paint()..color = AppColors.krimTerang.withAlpha(150),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// =============================================================================
// Kurva grafik tidur (halaman 1)
// =============================================================================

class _KurvaPainter extends CustomPainter {
  /// Kemajuan menggambar 0..1 (kurva tergambar dari kiri ke kanan).
  final double progres;
  _KurvaPainter(this.progres);

  /// Tinggi relatif tiap hari (0 = atas, 1 = bawah).
  static const List<double> _nilai = [0.55, 0.42, 0.62, 0.35, 0.50, 0.30, 0.22];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Tiga garis bantu samar.
    final bantu = Paint()
      ..strokeWidth = 1
      ..color = AppColors.hijauSedang.withAlpha(28);
    for (var i = 0; i < 3; i++) {
      final y = h * (0.15 + i * 0.35);
      canvas.drawLine(Offset(0, y), Offset(w, y), bantu);
    }

    final titik = <Offset>[
      for (var i = 0; i < _nilai.length; i++)
        Offset(w * i / (_nilai.length - 1), h * _nilai[i]),
    ];

    // Kurva halus: tiap ruas berupa kurva S antara dua titik berurutan.
    final garis = Path()..moveTo(titik.first.dx, titik.first.dy);
    for (var i = 0; i < titik.length - 1; i++) {
      final a = titik[i];
      final b = titik[i + 1];
      final tengah = (a.dx + b.dx) / 2;
      garis.cubicTo(tengah, a.dy, tengah, b.dy, b.dx, b.dy);
    }
    final area = Path.from(garis)
      ..lineTo(titik.last.dx, h)
      ..lineTo(titik.first.dx, h)
      ..close();

    // Semua digambar di dalam klip yang melebar sesuai kemajuan.
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(-4, -4, (w + 8) * progres, h + 8));
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.hijauSedang.withAlpha(70),
            AppColors.hijauSedang.withAlpha(0),
          ],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      garis,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..color = AppColors.hijauSedang,
    );
    for (var i = 0; i < titik.length; i++) {
      final terakhir = i == titik.length - 1;
      if (terakhir) {
        canvas.drawCircle(
          titik[i],
          9,
          Paint()..color = AppColors.hijauSedang.withAlpha(50),
        );
      }
      canvas.drawCircle(
          titik[i], terakhir ? 5 : 3.6, Paint()..color = Colors.white);
      canvas.drawCircle(
        titik[i],
        terakhir ? 5 : 3.6,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = terakhir ? AppColors.hijauTua : AppColors.hijauSedang,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _KurvaPainter old) => old.progres != progres;
}

// =============================================================================
// Cincin Sleep Score (halaman 2)
// =============================================================================

class _CincinPainter extends CustomPainter {
  final double nilai; // 0..1
  final double progres; // kemajuan animasi masuk 0..1
  _CincinPainter({required this.nilai, required this.progres});

  @override
  void paint(Canvas canvas, Size size) {
    const tebal = 10.0;
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: size.width / 2 - tebal / 2,
    );
    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = tebal
        ..color = AppColors.hijauMuda,
    );
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * nilai * progres,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = tebal
        ..strokeCap = StrokeCap.round
        ..color = AppColors.hijauSedang,
    );
  }

  @override
  bool shouldRepaint(covariant _CincinPainter old) =>
      old.progres != progres || old.nilai != nilai;
}

import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/servis_auth.dart';
import '../beranda/beranda_page.dart';

/// Halaman pertama saat aplikasi dibuka atau di-refresh.
/// Kalau masih ada sesi login yang sah, langsung ke Beranda.
/// Kalau tidak, tampilkan [tujuanBaru] (Login di web, Splash di aplikasi).
class GerbangAwal extends StatefulWidget {
  final Widget tujuanBaru;
  const GerbangAwal({super.key, required this.tujuanBaru});

  @override
  State<GerbangAwal> createState() => _GerbangAwalState();
}

class _GerbangAwalState extends State<GerbangAwal> {
  late final Future<bool> _cek = ServisAuth.instance.pulihkanSesi();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _cek,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Scaffold(
            backgroundColor: AppColors.krim,
            body: Center(
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: AppColors.hijauTua,
              ),
            ),
          );
        }
        if (snap.data == true) return const BerandaPage();
        return widget.tujuanBaru;
      },
    );
  }
}

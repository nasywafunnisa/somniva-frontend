import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'core/app_theme.dart';
import 'core/filter_gelap.dart';
import 'core/store_tema.dart';
import 'features/auth/gerbang_awal.dart';
import 'features/auth/login_page.dart';
import 'features/splash/splash_page.dart';
import 'core/servis_auth.dart';
import 'core/servis_notifikasi.dart';

/// Aktifkan lewat `--dart-define=LIHAT_SEBAGAI_APLIKASI=true` untuk melihat
/// tampilan aplikasi (splash dan onboarding) di Chrome saat pengembangan.
/// Tanpa opsi itu, web berjalan sebagai versi web asli.
const bool lihatSebagaiAplikasi =
    bool.fromEnvironment('LIHAT_SEBAGAI_APLIKASI');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Tema dibaca dulu supaya layar pertama sudah benar (tanpa berkedip terang).
  await StoreTema.instance.muat();
  await ServisNotifikasi.instance.siapkan();
  runApp(const SomnivaApp());
}

class SomnivaApp extends StatefulWidget {
  const SomnivaApp({super.key});

  @override
  State<SomnivaApp> createState() => _SomnivaAppState();
}

class _SomnivaAppState extends State<SomnivaApp> {
  final GlobalKey<NavigatorState> _kunciNavigator = GlobalKey<NavigatorState>();
  final GlobalKey<ScaffoldMessengerState> _kunciPesan =
      GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    ServisAuth.instance.sesiBerakhir.addListener(_kembaliKeMasuk);
  }

  @override
  void dispose() {
    ServisAuth.instance.sesiBerakhir.removeListener(_kembaliKeMasuk);
    super.dispose();
  }

  /// Sesi diakhiri server: kembali ke halaman Masuk dan beri tahu pengguna.
  void _kembaliKeMasuk() {
    final nav = _kunciNavigator.currentState;
    if (nav == null) return;
    nav.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
    _kunciPesan.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Sesimu berakhir. Silakan masuk lagi.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    // Web: langsung Login. Aplikasi: Splash dulu.
    final bool tampilWeb = kIsWeb && !lihatSebagaiAplikasi;

    return ListenableBuilder(
      listenable: StoreTema.instance,
      builder: (context, _) {
        return MaterialApp(
          title: 'Somniva',
          navigatorKey: _kunciNavigator,
          scaffoldMessengerKey: _kunciPesan,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.terang,
          builder: (context, child) {
            final mq = MediaQuery.of(context);
            final gelap = StoreTema.instance
                .gelapSekarang(MediaQuery.platformBrightnessOf(context));
            return MediaQuery(
              // Batasi pembesaran font sistem agar tata letak tidak pecah
              // di HP yang layarnya sempit atau ukuran fontnya dinaikkan.
              data: mq.copyWith(
                textScaler: mq.textScaler.clamp(
                  minScaleFactor: 0.9,
                  maxScaleFactor: 1.1,
                ),
              ),
              child: FilterGelap(
                aktif: gelap,
                child: child ?? const SizedBox.shrink(),
              ),
            );
          },
          // Cek dulu apakah masih ada sesi login (supaya refresh tidak
          // melempar pengguna ke halaman Login).
          home: GerbangAwal(
            tujuanBaru: tampilWeb ? const LoginPage() : const SplashPage(),
          ),
        );
      },
    );
  }
}

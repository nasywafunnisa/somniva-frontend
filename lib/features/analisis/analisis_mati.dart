import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../shared/kartu_somniva.dart';
import '../profil/bagian_profil.dart';

/// Penjelasan yang tampil di tempat kartu pola saat izin
/// "Analisis korelasi" dimatikan di Profil, Privasi data.
class KartuAnalisisMati extends StatelessWidget {
  const KartuAnalisisMati({super.key});

  @override
  Widget build(BuildContext context) {
    return const KartuSomniva(
      radius: 28,
      padding: EdgeInsets.fromLTRB(24, 28, 24, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.lock_outline_rounded,
              size: 34, color: AppColors.hijauSedang),
          SizedBox(height: 14),
          Text(
            'Analisis korelasi dimatikan',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: AppColors.hijauGelap,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Somniva tidak menghitung hubungan antara kebiasaan dan skor tidurmu. Kamu bisa mengaktifkannya lagi kapan saja di Profil, Privasi data.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w500,
              height: 1.45,
              color: AppColors.teksSekunder,
            ),
          ),
        ],
      ),
    );
  }
}

/// Halaman Pola & Korelasi versi HP saat analisis dimatikan.
class PolaMobileMati extends StatelessWidget {
  const PolaMobileMati({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.krimTerang,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      TombolKembaliKotak(),
                      const SizedBox(width: 16),
                      const Text(
                        'Pola & Korelasi',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          color: AppColors.hijauGelap,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const KartuAnalisisMati(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Isi Pola & Korelasi versi web saat analisis dimatikan.
class PolaWebMati extends StatelessWidget {
  const PolaWebMati({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Pola & Korelasi',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: AppColors.hijauGelap,
          ),
        ),
        SizedBox(height: 18),
        KartuAnalisisMati(),
      ],
    );
  }
}

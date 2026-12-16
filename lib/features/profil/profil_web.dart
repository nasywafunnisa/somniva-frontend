import 'package:flutter/material.dart';
import '../../core/store_tema.dart';
import '../../shared/ikon_tema.dart';
import '../../core/app_colors.dart';
import '../../shared/kartu_somniva.dart';
import 'bagian_profil.dart';
import 'form_profil_web.dart';
import 'dialog_ganti_sandi.dart';

/// Profil & Privasi untuk WEB (desain: Website UI 11).
class ProfilWeb extends StatelessWidget {
  const ProfilWeb({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _kepala(context),
        const SizedBox(height: 22),
        LayoutBuilder(
          builder: (context, box) {
            final dua = box.maxWidth >= 820;
            // Lebar isi kartu profil (tanpa padding) menentukan apakah
            // kolom Nama | Email dan Jam bangun | Target tidur berdampingan.
            final lebarIsi =
                (dua ? (box.maxWidth - 24) / 2 : box.maxWidth) - 64;
            final kiri = _kartuProfil(lebarIsi >= 520);
            final kanan = _kartuPrivasi();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (dua)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: kiri),
                      const SizedBox(width: 24),
                      Expanded(child: kanan),
                    ],
                  )
                else ...[
                  kiri,
                  const SizedBox(height: 20),
                  kanan,
                ],
                SizedBox(height: dua ? 24 : 20),
                _kartuKelola(context, dua),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _kepala(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Akun dan data pribadi',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w500,
                  color: AppColors.teksSekunder,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Profil & Privasi',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  color: AppColors.hijauGelap,
                ),
              ),
            ],
          ),
        ),
        Material(
          color: AppColors.krim,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: StoreTema.instance.balik,
            child: const IkonTema(ukuran: 46),
          ),
        ),
      ],
    );
  }

  Widget _kartuProfil(bool ganda) {
    return KartuSomniva(
      radius: 30,
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Profil & target tidur',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w700,
              color: AppColors.hijauGelap,
            ),
          ),
          const SizedBox(height: 22),
          FormProfilWeb(dua: ganda),
        ],
      ),
    );
  }

  Widget _kartuPrivasi() {
    return const KartuSomniva(
      radius: 30,
      padding: EdgeInsets.fromLTRB(32, 28, 32, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Privasi data',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w700,
              color: AppColors.hijauGelap,
            ),
          ),
          SizedBox(height: 6),
          DaftarIzinWeb(),
        ],
      ),
    );
  }

  Widget _kartuKelola(BuildContext context, bool dua) {
    final kiri = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Kelola data',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w700,
            color: AppColors.hijauGelap,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Unduh salinan datamu, ganti kata sandi, atau hapus riwayat tidur kapan saja.',
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w500,
            color: AppColors.teksSekunder,
          ),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            TombolGarisKecil(
              teks: 'Unduh data saya',
              onTap: () => AksiPrivasi.unduhData(context),
            ),
            TombolGarisKecil(
              teks: 'Ganti kata sandi',
              onTap: () => tampilkanGantiSandi(context),
            ),
            TombolGarisKecil(
              teks: 'Hapus riwayat tidur',
              onTap: () => AksiPrivasi.hapusRiwayat(context),
            ),
          ],
        ),
      ],
    );

    final kanan = Container(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
      decoration: BoxDecoration(
        color: AppColors.krim,
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Hapus akun & semua data',
            style: TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w700,
              color: AppColors.hijauGelap,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Penghapusan meminta konfirmasi dan tidak bisa dibatalkan.',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.teksSekunder,
            ),
          ),
          SizedBox(height: 14),
          TombolHapusAkun(),
        ],
      ),
    );

    return KartuSomniva(
      radius: 30,
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 28),
      child: dua
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 11, child: kiri),
                const SizedBox(width: 32),
                Expanded(flex: 10, child: kanan),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [kiri, const SizedBox(height: 22), kanan],
            ),
    );
  }
}

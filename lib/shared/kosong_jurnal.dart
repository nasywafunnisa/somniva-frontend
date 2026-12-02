import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/store_tidur.dart';
import 'kartu_somniva.dart';
import 'tombol_somniva.dart';

/// Kartu yang muncul di tempat data tidur, selama pengguna belum punya
/// catatan jurnal. Ikut berubah saat catatan sedang dimuat atau gagal dimuat.
class KosongJurnal extends StatelessWidget {
  final String judul;
  final String teks;

  /// Teks dan aksi tombol. Kalau [onTap] null, tombol tidak ditampilkan.
  final String tombol;
  final VoidCallback? onTap;

  const KosongJurnal({
    super.key,
    this.judul = 'Mulai catat tidurmu',
    this.teks =
        'Isi jurnal tidur pertamamu supaya skor, grafik, dan rekomendasi muncul di sini.',
    this.tombol = 'Isi jurnal pertama',
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: StoreTidur.instance,
      builder: (context, _) {
        final s = StoreTidur.instance;
        if (s.sedangMemuat) return _kartu(memuat: true);
        if (s.galatMuat != null) {
          return _kartu(
            judulUbah: 'Catatanmu belum bisa dimuat',
            teksUbah: s.galatMuat!,
            tombolUbah: 'Coba lagi',
            aksiUbah: s.muat,
          );
        }
        return _kartu();
      },
    );
  }

  Widget _kartu({
    bool memuat = false,
    String? judulUbah,
    String? teksUbah,
    String? tombolUbah,
    VoidCallback? aksiUbah,
  }) {
    final j = memuat ? 'Memuat catatanmu…' : (judulUbah ?? judul);
    final t = memuat
        ? 'Sebentar ya, kami mengambil jurnal tidurmu.'
        : (teksUbah ?? teks);
    final aksi = aksiUbah ?? onTap;
    final label = tombolUbah ?? tombol;

    return KartuSomniva(
      radius: 28,
      padding: const EdgeInsets.fromLTRB(28, 26, 28, 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: AppColors.hijauPastel,
              shape: BoxShape.circle,
            ),
            child: memuat
                ? const Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: AppColors.hijauTua,
                    ),
                  )
                : const Icon(Icons.nightlight_outlined,
                    size: 30, color: AppColors.hijauTua),
          ),
          const SizedBox(height: 16),
          Text(
            j,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: AppColors.hijauGelap,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            t,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w500,
              height: 1.45,
              color: AppColors.teksSekunder,
            ),
          ),
          if (!memuat && aksi != null) ...[
            const SizedBox(height: 20),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: TombolUtama(teks: label, onTap: aksi),
            ),
          ],
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../core/app_colors.dart';

/// Isi satu penjelasan istilah: judul, ringkasan, dan butir-butir rinciannya.
class Penjelasan {
  final String judul;
  final String ringkas;
  final List<String> butir;

  const Penjelasan({
    required this.judul,
    required this.ringkas,
    this.butir = const [],
  });
}

/// Penjelasan istilah yang tampil di aplikasi. Angka dan bobotnya mengikuti
/// rumus di HitungSkor dan StoreTidur; ubah di sini kalau rumusnya berubah.
class PenjelasanIstilah {
  PenjelasanIstilah._();

  static const sleepScore = Penjelasan(
    judul: 'Sleep Score',
    ringkas:
        'Angka 0 sampai 100 yang merangkum kebiasaan tidurmu semalam, dihitung dari enam hal berikut. Ini indikator edukatif dari kebiasaan yang kamu catat, bukan hasil pemeriksaan medis.',
    butir: [
      'Durasi tidur (40%): makin dekat dengan targetmu, makin tinggi.',
      'Tingkat stres (25%): makin tenang, makin tinggi.',
      'Konsistensi jadwal (15%): jam tidur yang teratur dari hari ke hari.',
      'Waktu mulai tidur (10%): paling baik sekitar pukul 22:30.',
      'Kafein (5%): makin sedikit dan makin pagi, makin baik.',
      'Gadget sebelum tidur (5%): makin singkat, makin baik.',
    ],
  );

  static const sleepDebt = Penjelasan(
    judul: 'Sleep Debt',
    ringkas:
        'Selisih antara waktu tidur yang kamu targetkan dan yang benar-benar kamu dapat, dihitung dari catatan 7 hari terakhir. Nilainya tidak pernah negatif.',
    butir: [
      'Contoh: target 8 jam dan 5 malam tercatat berarti 40 jam. Kalau total tidurmu 36 jam, Sleep Debt-mu 4 jam.',
      'Makin kecil angkanya, makin dekat kamu dengan target tidurmu.',
    ],
  );

  static const konsistensi = Penjelasan(
    judul: 'Konsistensi jadwal',
    ringkas:
        'Seberapa teratur jam mulai tidurmu dalam 7 hari terakhir, dari 0 sampai 100%.',
    butir: [
      'Makin kecil selisih jam tidur antar hari, makin tinggi nilainya.',
      'Butuh minimal 2 catatan supaya bisa dihitung.',
    ],
  );
}

/// Ikon (i) kecil. Diarahkan kursor muncul tooltip, diklik membuka dialog
/// penjelasan istilah.
class TombolInfo extends StatelessWidget {
  final Penjelasan penjelasan;

  const TombolInfo({super.key, required this.penjelasan});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Apa itu ${penjelasan.judul}?',
      onPressed: () => tampilkanPenjelasan(context, penjelasan),
      icon: const Icon(
        Icons.info_outline_rounded,
        size: 18,
        color: AppColors.teksSekunder,
      ),
      padding: const EdgeInsets.all(4),
      constraints: const BoxConstraints(),
      visualDensity: VisualDensity.compact,
    );
  }
}

/// Membuka dialog penjelasan dengan gaya yang sama dengan dialog lain.
Future<void> tampilkanPenjelasan(BuildContext context, Penjelasan p) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(
        p.judul,
        style: const TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w800,
          color: AppColors.hijauGelap,
        ),
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                p.ringkas,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  height: 1.45,
                  color: AppColors.teksSekunder,
                ),
              ),
              if (p.butir.isNotEmpty) const SizedBox(height: 12),
              for (final b in p.butir)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '•  ',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.hijauGelap,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          b,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w500,
                            height: 1.4,
                            color: AppColors.hijauGelap,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        ElevatedButton(
          onPressed: () => Navigator.of(ctx).pop(),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.hijauTua,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
          ),
          child: const Text(
            'Mengerti',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
}

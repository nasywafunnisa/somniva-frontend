import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/entri_tidur.dart';
import 'tema_slider_jurnal.dart';

const int _maksMenit = 240;
const int _langkahMenit = 10;

/// Dialog untuk mengatur lama memakai layar sebelum tidur.
/// Mengembalikan jumlah menit yang dipilih, atau null kalau dibatalkan.
Future<int?> tampilkanDialogLayar(
  BuildContext context, {
  required int menitAwal,
}) {
  var nilai = menitAwal.toDouble();
  return showDialog<int>(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setDialog) {
          return AlertDialog(
            backgroundColor: AppColors.krimTerang,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            title: const Text(
              'Layar sebelum tidur',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.hijauGelap,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  EntriTidur.formatDurasi(nilai.round()),
                  style: const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    color: AppColors.hijauGelap,
                  ),
                ),
                const SizedBox(height: 6),
                SliderTheme(
                  data: temaSliderJurnal(context),
                  child: Slider(
                    value: nilai,
                    min: 0,
                    max: _maksMenit.toDouble(),
                    divisions: _maksMenit ~/ _langkahMenit,
                    onChanged: (v) => setDialog(() => nilai = v),
                  ),
                ),
                const Text(
                  'Geser untuk mengatur lama memakai HP atau layar lain satu jam sebelum tidur.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                    color: AppColors.teksSekunder,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Batal',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.teksSekunder,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, nilai.round()),
                child: const Text(
                  'Simpan',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.hijauTua,
                  ),
                ),
              ),
            ],
          );
        },
      );
    },
  );
}

import 'package:flutter/material.dart';
import '../../core/app_colors.dart';

/// Jarak sisi slider stres: lingkaran sentuh dikecilkan sebesar ini supaya
/// angka 1 sampai 5 di bawahnya pas sejajar dengan titik geser.
const double insetSliderStres = 14;

/// Tema slider umum halaman Jurnal Tidur.
SliderThemeData temaSliderJurnal(BuildContext context) {
  return SliderTheme.of(context).copyWith(
    trackHeight: 8,
    activeTrackColor: AppColors.hijauSedang,
    inactiveTrackColor: AppColors.hijauMuda,
    thumbColor: AppColors.hijauTua,
    overlayColor: const Color(0x3374836A),
    activeTickMarkColor: Colors.transparent,
    inactiveTickMarkColor: Colors.transparent,
    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
  );
}

/// Tema slider stres: sama dengan [temaSliderJurnal] dengan lingkaran sentuh
/// yang lebih kecil.
SliderThemeData temaSliderStres(BuildContext context) {
  return temaSliderJurnal(context).copyWith(
    overlayShape: const RoundSliderOverlayShape(overlayRadius: insetSliderStres),
  );
}

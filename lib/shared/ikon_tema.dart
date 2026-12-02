import 'package:flutter/material.dart';
import '../core/app_colors.dart';

/// Isi tombol "ganti tema" (ikon bulan) beserta tooltip-nya.
/// Dipasang sebagai anak InkWell yang memanggil StoreTema.instance.balik,
/// sehingga ukuran dan tooltip seragam di semua halaman.
class IkonTema extends StatelessWidget {
  /// Lebar dan tinggi area tombol.
  final double ukuran;

  const IkonTema({super.key, required this.ukuran});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Ganti tema terang / gelap',
      waitDuration: const Duration(milliseconds: 300),
      child: SizedBox(
        width: ukuran,
        height: ukuran,
        child: const Icon(
          Icons.dark_mode_outlined,
          size: 20,
          color: AppColors.hijauGelap,
        ),
      ),
    );
  }
}

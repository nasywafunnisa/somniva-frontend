import 'package:flutter/material.dart';
import '../core/app_colors.dart';

/// Menampilkan dialog konfirmasi untuk tindakan yang tidak bisa dibatalkan
/// (hapus, keluar, mulai ulang). Mengembalikan true hanya bila pengguna
/// menekan tombol aksi; Batal atau menutup dialog mengembalikan false.
///
/// [judul] berupa pertanyaan singkat, [isi] menjelaskan akibatnya, dan
/// [tombol] adalah label tombol aksi (misalnya "Hapus").
Future<bool> tampilkanKonfirmasi(
  BuildContext context, {
  required String judul,
  required String isi,
  required String tombol,
}) async {
  final ya = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(
        judul,
        style: const TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w800,
          color: AppColors.hijauGelap,
        ),
      ),
      content: Text(
        isi,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          height: 1.45,
          color: AppColors.teksSekunder,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text(
            'Batal',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.hijauGelap,
            ),
          ),
        ),
        // Tombol aksi terisi hijau tua + teks putih (sama dengan tombol utama
        // lain), jadi tetap jelas di mode terang maupun gelap.
        ElevatedButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.hijauTua,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
          ),
          child: Text(
            tombol,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
  return ya ?? false;
}

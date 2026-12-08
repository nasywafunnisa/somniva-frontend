import 'package:flutter/material.dart';
import '../../../core/app_colors.dart';

/// Deretan chip filter (contoh: Semua | Aktif | Nonaktif).
/// [petunjuk] (opsional) berisi penjelasan per pilihan, tampil sebagai tooltip.
class ChipFilterAdmin extends StatelessWidget {
  final List<String> opsi;
  final String terpilih;
  final ValueChanged<String> onPilih;
  final Map<String, String> petunjuk;

  const ChipFilterAdmin({
    super.key,
    required this.opsi,
    required this.terpilih,
    required this.onPilih,
    this.petunjuk = const {},
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [for (final o in opsi) _chip(o)],
    );
  }

  Widget _chip(String o) {
    final chip = Material(
      color: o == terpilih ? AppColors.hijauTua : AppColors.krim,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => onPilih(o),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          child: Text(
            o,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: o == terpilih ? Colors.white : AppColors.hijauGelap,
            ),
          ),
        ),
      ),
    );
    final pesan = petunjuk[o];
    return pesan == null ? chip : chip.denganTooltip(pesan);
  }
}

/// Lencana status kecil. [menonjol] = hijau pastel (Aktif/Terbit),
/// selain itu krim (Nonaktif/Draf).
class LencanaStatusAdmin extends StatelessWidget {
  final String teks;
  final bool menonjol;

  const LencanaStatusAdmin({
    super.key,
    required this.teks,
    required this.menonjol,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
      decoration: BoxDecoration(
        color: menonjol ? AppColors.hijauPastel : AppColors.krim,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        teks,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.hijauGelap,
        ),
      ),
    );
  }
}

/// Tombol kecil bulat di baris tabel (contoh: Detail, Nonaktifkan).
/// Tombol kecil di baris tabel. [tooltip] menjelaskan fungsinya saat kursor diarahkan.
class TombolKecilAdmin extends StatelessWidget {
  final String teks;
  final VoidCallback onTap;
  final String? tooltip;

  const TombolKecilAdmin({
    super.key,
    required this.teks,
    required this.onTap,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final tombol = Material(
      color: AppColors.krim,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          child: Text(
            teks,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.hijauGelap,
            ),
          ),
        ),
      ),
    );
    if (tooltip == null) return tombol;
    return Tooltip(
      message: tooltip!,
      waitDuration: const Duration(milliseconds: 300),
      child: tombol,
    );
  }
}

/// Dialog "Apakah Anda yakin?" yang seragam di seluruh halaman admin.
/// Mengembalikan true hanya kalau pengguna menekan tombol lanjut.
Future<bool> konfirmasiAdmin(
  BuildContext context, {
  required String judul,
  required String isi,
  String labelYa = 'Ya, lanjutkan',
}) async {
  final ya = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(
        judul,
        style: const TextStyle(
          fontSize: 20,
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
          style: TextButton.styleFrom(foregroundColor: AppColors.hijauGelap),
          child: const Text('Batal',
              style: TextStyle(fontWeight: FontWeight.w700)),
        ),
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.hijauTua,
            foregroundColor: Colors.white,
          ),
          child: Text(labelYa,
              style: const TextStyle(fontWeight: FontWeight.w700)),
        ),
      ],
    ),
  );
  return ya == true;
}

/// Ikon (i) kecil: tooltip saat disorot, penjelasan lengkap saat diklik.
class BantuanAdmin extends StatelessWidget {
  final String judul;
  final String penjelasan;

  const BantuanAdmin(
      {super.key, required this.judul, required this.penjelasan});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Klik untuk penjelasan',
      waitDuration: const Duration(milliseconds: 300),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            title: Text(
              judul,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.hijauGelap,
              ),
            ),
            content: Text(
              penjelasan,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                height: 1.45,
                color: AppColors.teksSekunder,
              ),
            ),
            actions: [
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.hijauTua,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Mengerti',
                    style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ),
        child: const Padding(
          padding: EdgeInsets.all(2),
          child: Icon(Icons.info_outline_rounded,
              size: 18, color: AppColors.teksSekunder),
        ),
      ),
    );
  }
}

/// Memberi tooltip (kotak teks penjelas) pada widget apa pun.
/// Pemakaian: `TombolApa(...).denganTooltip('Penjelasan singkat')`.
extension TooltipWidgetAdmin on Widget {
  Widget denganTooltip(String pesan) => Tooltip(
        message: pesan,
        waitDuration: const Duration(milliseconds: 300),
        child: this,
      );
}

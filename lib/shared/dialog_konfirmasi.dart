import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import 'kolom_teks_somniva.dart';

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

/// Dialog konfirmasi yang meminta pengguna mengetik kata sandinya (untuk
/// tindakan paling berisiko seperti hapus akun). Mengembalikan kata sandi
/// yang diketik, atau null bila dibatalkan.
Future<String?> tampilkanKonfirmasiSandi(
  BuildContext context, {
  required String judul,
  required String isi,
  required String tombol,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _DialogSandi(judul: judul, isi: isi, tombol: tombol),
  );
}

class _DialogSandi extends StatefulWidget {
  final String judul;
  final String isi;
  final String tombol;

  const _DialogSandi({
    required this.judul,
    required this.isi,
    required this.tombol,
  });

  @override
  State<_DialogSandi> createState() => _DialogSandiState();
}

class _DialogSandiState extends State<_DialogSandi> {
  final _kunci = GlobalKey<FormState>();
  final _sandi = TextEditingController();

  @override
  void dispose() {
    _sandi.dispose();
    super.dispose();
  }

  /// Menutup dialog dengan kata sandi bila isiannya tidak kosong.
  void _lanjut() {
    if (_kunci.currentState?.validate() ?? false) {
      Navigator.of(context).pop(_sandi.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(
        widget.judul,
        style: const TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w800,
          color: AppColors.hijauGelap,
        ),
      ),
      content: Form(
        key: _kunci,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.isi,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                height: 1.45,
                color: AppColors.teksSekunder,
              ),
            ),
            const SizedBox(height: 16),
            KolomTeks(
              label: 'Kata sandi',
              controller: _sandi,
              hint: 'Masukkan kata sandimu',
              sembunyikan: true,
              aksi: TextInputAction.done,
              onSubmitted: (_) => _lanjut(),
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'Kata sandi wajib diisi' : null,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(
            'Batal',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.hijauGelap,
            ),
          ),
        ),
        ElevatedButton(
          onPressed: _lanjut,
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
            widget.tombol,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

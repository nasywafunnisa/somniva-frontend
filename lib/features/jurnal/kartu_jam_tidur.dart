import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../shared/kartu_somniva.dart';

const EdgeInsets _paddingKartu = EdgeInsets.fromLTRB(20, 18, 20, 18);
const double _radiusKartu = 26;

const TextStyle _gayaLabel = TextStyle(
  fontSize: 13.5,
  fontWeight: FontWeight.w500,
  color: AppColors.teksSekunder,
);

const TextStyle _gayaAngka = TextStyle(
  fontSize: 36,
  fontWeight: FontWeight.w800,
  height: 1.15,
  color: AppColors.hijauGelap,
);

/// Label kecil di atas dan angka besar di bawah. Angka dikunci satu baris
/// dan mengecil sendiri kalau kartunya sempit, supaya "23:00" tidak terpecah.
class _IsiKartuAngka extends StatelessWidget {
  final String label;
  final String nilai;
  const _IsiKartuAngka({required this.label, required this.nilai});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: _gayaLabel),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(nilai, maxLines: 1, style: _gayaAngka),
        ),
      ],
    );
  }
}

/// Kartu waktu tidur atau waktu bangun. Diketuk untuk memilih jam.
class KartuJamTidur extends StatelessWidget {
  final String label;
  final String nilai;
  final VoidCallback onTap;
  const KartuJamTidur({
    super.key,
    required this.label,
    required this.nilai,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: KartuSomniva(
          radius: _radiusKartu,
          padding: _paddingKartu,
          child: _IsiKartuAngka(label: label, nilai: nilai),
        ),
      ),
    );
  }
}

/// Kartu lama tidur (hanya di layout lebar), bentuknya sama dengan kartu jam.
class KartuLamaTidur extends StatelessWidget {
  final String durasi;
  const KartuLamaTidur({super.key, required this.durasi});

  @override
  Widget build(BuildContext context) {
    return KartuSomniva(
      warna: AppColors.hijauMuda,
      radius: _radiusKartu,
      padding: _paddingKartu,
      child: _IsiKartuAngka(label: 'Lama tidur', nilai: durasi),
    );
  }
}

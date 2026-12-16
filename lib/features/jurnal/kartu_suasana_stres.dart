import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/entri_tidur.dart';
import '../../shared/chip_hover.dart';
import '../../shared/kartu_somniva.dart';
import 'tema_slider_jurnal.dart';

const List<String> _suasana = ['Cemas', 'Biasa', 'Tenang', 'Semangat'];

/// Keterangan tiap angka tingkat stres (1 sampai 5).
const List<String> _ketStres = [
  'Sangat rendah',
  'Rendah',
  'Sedang',
  'Tinggi',
  'Sangat tinggi',
];

const double _jarakChip = 10;
const double _lebarAngkaStres = 24;

const TextStyle _gayaJudul = TextStyle(
  fontSize: 19,
  fontWeight: FontWeight.w700,
  color: AppColors.hijauGelap,
);

const TextStyle _gayaKet = TextStyle(
  fontSize: 14.5,
  fontWeight: FontWeight.w500,
  color: AppColors.teksSekunder,
);

const TextStyle _gayaUjung = TextStyle(
  fontSize: 12.5,
  fontWeight: FontWeight.w500,
  color: AppColors.teksSekunder,
);

/// Kartu pilihan suasana hati dan tingkat stres.
///
/// Tidak menyimpan state sendiri: perubahan dikirim lewat [onUbah] sebagai
/// entri baru. [sebaris] menyusun keempat chip suasana dalam satu baris
/// (web); selain itu dua kolom sama lebar.
class KartuSuasanaStres extends StatelessWidget {
  final EntriTidur entri;
  final ValueChanged<EntriTidur> onUbah;
  final bool sebaris;
  const KartuSuasanaStres({
    super.key,
    required this.entri,
    required this.onUbah,
    this.sebaris = false,
  });

  @override
  Widget build(BuildContext context) {
    return KartuSomniva(
      radius: 28,
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Suasana hati', style: _gayaJudul),
          const SizedBox(height: 14),
          _pilihanSuasana(),
          const SizedBox(height: 22),
          _kepalaStres(),
          _sliderStres(context),
          _angkaStres(),
          const SizedBox(height: 6),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Sangat rendah', style: _gayaUjung),
              Text('Sangat tinggi', style: _gayaUjung),
            ],
          ),
        ],
      ),
    );
  }

  /// Satu chip pilihan suasana hati, teksnya di tengah.
  Widget _chipSuasana(String s) {
    final aktif = s == entri.suasana;
    return ChipHover(
      aktif: aktif,
      onTap: () => onUbah(entri.salin(suasana: s)),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Center(
        child: Text(
          s,
          style: TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w700,
            color: aktif ? Colors.white : AppColors.hijauGelap,
          ),
        ),
      ),
    );
  }

  Widget _pilihanSuasana() {
    if (sebaris) {
      return Row(
        children: [
          for (var i = 0; i < _suasana.length; i++) ...[
            if (i > 0) const SizedBox(width: _jarakChip),
            Expanded(child: _chipSuasana(_suasana[i])),
          ],
        ],
      );
    }
    return LayoutBuilder(
      builder: (context, box) {
        final lebar = ((box.maxWidth - _jarakChip) / 2).floorToDouble();
        return Wrap(
          spacing: _jarakChip,
          runSpacing: _jarakChip,
          children: [
            for (final s in _suasana)
              SizedBox(width: lebar, child: _chipSuasana(s)),
          ],
        );
      },
    );
  }

  Widget _kepalaStres() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text('Tingkat stres', style: _gayaJudul),
        Text(
          '${entri.stres} dari 5 · ${_ketStres[entri.stres - 1]}',
          style: _gayaKet,
        ),
      ],
    );
  }

  Widget _sliderStres(BuildContext context) {
    return SliderTheme(
      data: temaSliderStres(context),
      child: Slider(
        value: entri.stres.toDouble(),
        min: 1,
        max: 5,
        divisions: 4,
        onChanged: (v) => onUbah(entri.salin(stres: v.round())),
      ),
    );
  }

  /// Angka 1 sampai 5 tepat di bawah titik geser; angka terpilih ditebalkan.
  Widget _angkaStres() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: insetSliderStres - 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (var n = 1; n <= 5; n++)
            GestureDetector(
              onTap: () => onUbah(entri.salin(stres: n)),
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: SizedBox(
                  width: _lebarAngkaStres,
                  child: Text(
                    '$n',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight:
                          n == entri.stres ? FontWeight.w800 : FontWeight.w500,
                      color: n == entri.stres
                          ? AppColors.hijauGelap
                          : AppColors.teksSekunder,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

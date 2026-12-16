import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/entri_tidur.dart';
import '../../shared/kartu_somniva.dart';

/// Batas cangkir kafein yang bisa dicatat dalam sehari.
const int _maksCangkir = 8;

const TextStyle _gayaJudul = TextStyle(
  fontSize: 18,
  fontWeight: FontWeight.w700,
  color: AppColors.hijauGelap,
);

const TextStyle _gayaKet = TextStyle(
  fontSize: 14.5,
  fontWeight: FontWeight.w500,
  color: AppColors.teksSekunder,
);

/// Kartu kebiasaan harian: kafein, aktivitas fisik, dan layar sebelum tidur.
///
/// Tidak menyimpan state sendiri: perubahan dikirim lewat [onUbah] sebagai
/// entri baru. Pemilihan jam kafein dan durasi layar dilakukan oleh pemanggil
/// lewat [onUbahJamKafein] dan [onUbahLayar].
class KartuKebiasaan extends StatelessWidget {
  final EntriTidur entri;
  final ValueChanged<EntriTidur> onUbah;
  final VoidCallback onUbahJamKafein;
  final VoidCallback onUbahLayar;
  const KartuKebiasaan({
    super.key,
    required this.entri,
    required this.onUbah,
    required this.onUbahJamKafein,
    required this.onUbahLayar,
  });

  @override
  Widget build(BuildContext context) {
    return KartuSomniva(
      radius: 28,
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
      child: Column(
        // Saat kartu dipaksa setinggi kartu di sebelahnya (web), jarak antarbaris melebar.
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _barisKafein(),
          const SizedBox(height: 20),
          _barisAktivitas(),
          const SizedBox(height: 20),
          _barisLayar(),
        ],
      ),
    );
  }

  Widget _barisKafein() {
    final adaKafein = entri.kafein > 0;
    return _BarisKebiasaan(
      judul: 'Kafein',
      keterangan: adaKafein
          ? '${entri.kafein} cangkir · terakhir ${EntriTidur.formatJam(entri.kafeinTerakhir)}'
          : 'Tidak minum kafein',
      onTapKeterangan: onUbahJamKafein,
      aksi: [
        _TombolKotak(
          ikon: Icons.remove,
          onTap: () {
            if (entri.kafein > 0) onUbah(entri.salin(kafein: entri.kafein - 1));
          },
        ),
        const SizedBox(width: 12),
        _TombolKotak(
          ikon: Icons.add,
          onTap: () {
            if (entri.kafein < _maksCangkir) {
              onUbah(entri.salin(kafein: entri.kafein + 1));
            }
          },
        ),
      ],
    );
  }

  Widget _barisAktivitas() {
    return _BarisKebiasaan(
      judul: 'Aktivitas fisik',
      keterangan:
          entri.aktif ? 'Bergerak ≥ 30 menit' : 'Belum bergerak hari ini',
      aksi: [
        _Pil(
          teks: entri.aktif ? 'Ya' : 'Tidak',
          aktif: entri.aktif,
          onTap: () => onUbah(entri.salin(aktif: !entri.aktif)),
        ),
      ],
    );
  }

  Widget _barisLayar() {
    return _BarisKebiasaan(
      judul: 'Gadget sebelum tidur',
      keterangan: '${EntriTidur.formatDurasi(entri.gadgetMenit)} layar',
      aksi: [_Pil(teks: 'Ubah', aktif: false, onTap: onUbahLayar)],
    );
  }
}

/// Satu baris: judul dan keterangan di kiri, kontrol di kanan.
class _BarisKebiasaan extends StatelessWidget {
  final String judul;
  final String keterangan;
  final VoidCallback? onTapKeterangan;
  final List<Widget> aksi;
  const _BarisKebiasaan({
    required this.judul,
    required this.keterangan,
    required this.aksi,
    this.onTapKeterangan,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(judul, style: _gayaJudul),
              const SizedBox(height: 2),
              GestureDetector(
                onTap: onTapKeterangan,
                child: Text(keterangan, style: _gayaKet),
              ),
            ],
          ),
        ),
        ...aksi,
      ],
    );
  }
}

class _TombolKotak extends StatelessWidget {
  final IconData ikon;
  final VoidCallback onTap;
  const _TombolKotak({required this.ikon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.krim,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: SizedBox(
          width: 50,
          height: 50,
          child: Icon(ikon, size: 22, color: AppColors.hijauGelap),
        ),
      ),
    );
  }
}

class _Pil extends StatelessWidget {
  final String teks;
  final bool aktif;
  final VoidCallback onTap;
  const _Pil({required this.teks, required this.aktif, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: aktif ? AppColors.hijauTua : AppColors.krim,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minWidth: 76),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          alignment: Alignment.center,
          child: Text(
            teks,
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: aktif ? Colors.white : AppColors.hijauGelap,
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../core/store_tema.dart';
import '../../core/app_colors.dart';
import '../../core/artikel_tidur.dart';
import '../../shared/kartu_somniva.dart';
import '../../shared/tombol_somniva.dart';
import 'artikel_page.dart';
import 'bagian_edukasi.dart';
import 'ilustrasi_artikel.dart';

/// Edukasi Tidur untuk WEB (desain: Website UI 09).
class EdukasiWeb extends StatefulWidget {
  const EdukasiWeb({super.key});

  @override
  State<EdukasiWeb> createState() => _EdukasiWebState();
}

class _EdukasiWebState extends State<EdukasiWeb> {
  String _kategori = 'Semua';
  String _kata = '';

  void _buka(ArtikelTidur a) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ArtikelPage(artikel: a)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasil = ArtikelTidur.cari(kategori: _kategori, kata: _kata);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _kepala(context),
        const SizedBox(height: 22),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: ChipKategori(
                terpilih: _kategori,
                onPilih: (k) => setState(() => _kategori = k),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '${hasil.length} artikel',
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: AppColors.teksSekunder,
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        if (hasil.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Text(
              'Belum ada artikel yang cocok. Coba kata kunci atau kategori lain.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w500,
                color: AppColors.teksSekunder,
              ),
            ),
          )
        else
          _grid(hasil),
        const SizedBox(height: 22),
        _bannerRelaksasi(context),
      ],
    );
  }

  Widget _kepala(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 20,
      runSpacing: 16,
      children: [
        const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Artikel dan tips',
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w500,
                color: AppColors.teksSekunder,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Edukasi Tidur',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                color: AppColors.hijauGelap,
              ),
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 300,
              child: KotakCari(
                hint: 'Cari artikel',
                onUbah: (v) => setState(() => _kata = v),
              ),
            ),
            const SizedBox(width: 12),
            Material(
              color: AppColors.krim,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: StoreTema.instance.balik,
                child: const SizedBox(
                  width: 46,
                  height: 46,
                  child: Icon(Icons.dark_mode_outlined,
                      size: 20, color: AppColors.hijauGelap),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Teks pengantar artikel unggulan (sesuai desain).
  static const Map<String, String> _pengantar = {
    'jam-konsisten':
        'Tubuhmu punya jam biologis yang bekerja paling baik bila tidur dan bangun di waktu yang sama setiap hari.',
  };

  Widget _grid(List<ArtikelTidur> daftar) {
    return LayoutBuilder(
      builder: (context, box) {
        const jarak = 22.0;
        final lebar = box.maxWidth;
        final kolom = lebar >= 900 ? 3 : (lebar >= 560 ? 2 : 1);

        final baris = <Widget>[];
        var sisa = daftar;

        // Baris pertama: artikel unggulan (lebar) + satu kartu biasa.
        if (kolom == 3) {
          final unggulan = _kartuUnggulan(daftar.first, false);
          if (daftar.length > 1) {
            baris.add(IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 2, child: unggulan),
                  const SizedBox(width: jarak),
                  Expanded(child: _kartuArtikel(daftar[1], 160)),
                ],
              ),
            ));
            sisa = daftar.sublist(2);
          } else {
            baris.add(unggulan);
            sisa = const [];
          }
        } else {
          baris.add(_kartuUnggulan(daftar.first, true));
          sisa = daftar.sublist(1);
        }

        // Baris berikutnya: kartu biasa, sebanyak [kolom] per baris.
        for (var i = 0; i < sisa.length; i += kolom) {
          final potong = sisa.skip(i).take(kolom).toList();
          baris.add(IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var k = 0; k < kolom; k++) ...[
                  if (k > 0) const SizedBox(width: jarak),
                  Expanded(
                    child: k < potong.length
                        ? _kartuArtikel(potong[k], 160)
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ));
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < baris.length; i++) ...[
              if (i > 0) const SizedBox(height: jarak),
              baris[i],
            ],
          ],
        );
      },
    );
  }

  Widget _kartuUnggulan(ArtikelTidur a, bool susun) {
    final gambar = IlustrasiArtikel(
      artikel: a,
      tinggi: susun ? 190 : 235,
    );
    final teks = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          a.judul,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            height: 1.2,
            color: AppColors.hijauGelap,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          _pengantar[a.id] ?? a.ringkas,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            height: 1.45,
            color: AppColors.teksSekunder,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          a.meta,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
            color: AppColors.teksSekunder,
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Baca artikel →',
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            color: AppColors.hijauGelap,
          ),
        ),
      ],
    );

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => _buka(a),
        child: _KartuHover(
          child: susun
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    gambar,
                    const SizedBox(height: 18),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
                      child: teks,
                    ),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(flex: 10, child: gambar),
                    const SizedBox(width: 24),
                    Expanded(
                      flex: 9,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: teks,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _kartuArtikel(ArtikelTidur a, double tinggiGambar) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => _buka(a),
        child: _KartuHover(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              IlustrasiArtikel(
                artikel: a,
                tinggi: tinggiGambar,
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  a.judul,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                    color: AppColors.hijauGelap,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
                child: Text(
                  a.meta,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.teksSekunder,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bannerRelaksasi(BuildContext context) {
    return KartuSomniva(
      warna: AppColors.krim,
      radius: 30,
      padding: const EdgeInsets.fromLTRB(32, 26, 32, 26),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 24,
        runSpacing: 16,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Relaksasi sebelum tidur',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.hijauGelap,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Panduan pernapasan 4–7–8, pernapasan kotak, dan relaksasi otot. Latihannya paling nyaman dilakukan di aplikasi saat kamu sudah berbaring.',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w500,
                    height: 1.45,
                    color: AppColors.teksSekunder,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 290,
            child: TombolUtama(
              teks: 'Lanjutkan latihan di aplikasi',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    behavior: SnackBarBehavior.floating,
                    content: Text(
                      'Latihan Relaksasi ada di tampilan HP. Perkecil jendela atau buka Somniva di HP.',
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu artikel dengan efek hover: naik sedikit, bayangan dan garis tepi
/// menguat. Hanya memakai warna palet supaya aman di mode gelap.
class _KartuHover extends StatefulWidget {
  final Widget child;
  const _KartuHover({required this.child});

  @override
  State<_KartuHover> createState() => _KartuHoverState();
}

class _KartuHoverState extends State<_KartuHover> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(0, _hover ? -5 : 0, 0),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: _hover ? AppColors.titikMati : const Color(0xFFEFEADC),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Color(_hover ? 0x332F3A2B : 0x142F3A2B),
              blurRadius: _hover ? 32 : 22,
              offset: Offset(0, _hover ? 16 : 8),
            ),
          ],
        ),
        child: widget.child,
      ),
    );
  }
}

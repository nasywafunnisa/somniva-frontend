import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import 'jurnal_tidur_isi.dart';

/// Halaman "Catat tidur" untuk tampilan WEB (dibuka dari Dashboard).
/// Layar lebar memakai dua kolom, layar sempit satu kolom (lihat JurnalTidurIsi).
/// Tombol kembali sejajar dengan tepi kiri konten.
class JurnalWebPage extends StatelessWidget {
  const JurnalWebPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.krimTerang,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) {
            // Lebar: dua kolom (maks 1080). Sempit: satu kolom (maks 560).
            final lebar = box.maxWidth >= 980;
            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: lebar ? 1080.0 : 560.0),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: lebar ? 28 : 0),
                  child: Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(lebar ? 0 : 22, 20, 0, 0),
                        child: Row(
                          children: [
                            Material(
                              color: AppColors.krim,
                              borderRadius: BorderRadius.circular(16),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () => Navigator.of(context).pop(),
                                child: const SizedBox(
                                  width: 46,
                                  height: 46,
                                  child: Icon(
                                    Icons.arrow_back_ios_new_rounded,
                                    size: 16,
                                    color: AppColors.hijauGelap,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            const Text(
                              'Kembali ke Dashboard',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.teksSekunder,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: JurnalTidurIsi(
                          setelahSimpan: () => Navigator.of(context).pop(true),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

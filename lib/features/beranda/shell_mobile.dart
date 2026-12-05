import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../shared/halaman_segera.dart';
import '../../core/nav_app.dart';
import '../analisis/score_mobile_page.dart';
import '../program/program_mobile.dart';
import '../jurnal/jurnal_tidur_isi.dart';
import '../profil/profil_page.dart';
import 'dashboard_mobile.dart';

class _TabHp {
  final String nama;
  final IconData ikon;
  const _TabHp(this.nama, this.ikon);
}

/// Kerangka HP setelah login: isi halaman + tab navigasi di bawah.
class ShellMobile extends StatefulWidget {
  const ShellMobile({super.key});

  @override
  State<ShellMobile> createState() => _ShellMobileState();
}

class _ShellMobileState extends State<ShellMobile> {
  int _terpilih = 0;

  @override
  void initState() {
    super.initState();
    NavApp.tabHp.addListener(_dariLuar);
  }

  @override
  void dispose() {
    NavApp.tabHp.removeListener(_dariLuar);
    super.dispose();
  }

  /// Dipanggil kalau halaman lain meminta pindah tab.
  void _dariLuar() {
    final v = NavApp.tabHp.value;
    if (v == null) return;
    NavApp.tabHp.value = null;
    if (mounted) setState(() => _terpilih = v);
  }

  static const List<_TabHp> _tab = [
    _TabHp('Beranda', Icons.home_outlined),
    _TabHp('Jurnal', Icons.description_outlined),
    _TabHp('Analisis', Icons.bar_chart_rounded),
    _TabHp('Program', Icons.check_rounded),
    _TabHp('Profil', Icons.person_outline_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.krimTerang,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: _isiTab(),
          ),
        ),
      ),
      bottomNavigationBar: _navigasi(),
    );
  }

  Widget _isiTab() {
    switch (_terpilih) {
      case 0:
        return DashboardMobile(
          onCatat: () => setState(() => _terpilih = 1),
          onLihatSkor: () => setState(() => _terpilih = 2),
          onLihatProgram: () => setState(() => _terpilih = 3),
        );
      case 1:
        // Setelah simpan, langsung lihat Sleep Score (tab Analisis).
        return JurnalTidurIsi(
          setelahSimpan: () => setState(() => _terpilih = 2),
        );
      case 2:
        return ScoreMobilePage(
          onKembali: () => setState(() => _terpilih = 0),
        );
      case 3:
        return const ProgramMobile();
      case 4:
        return const ProfilTab();
      default:
        return HalamanSegera(judul: _tab[_terpilih].nama);
    }
  }

  /// Bar navigasi melayang di bawah layar: ikon garis, label, dan garis
  /// penanda di bawah label tab yang aktif.
  Widget _navigasi() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: const Color(0xFFEFEADC)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1F2F3A2B),
                    blurRadius: 24,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: List.generate(_tab.length, (i) => _itemNavigasi(i)),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Satu tab di bar navigasi. Tab aktif: warna hijau, teks tebal, dan garis
  /// penanda yang memanjang pelan dari nol.
  Widget _itemNavigasi(int i) {
    final aktif = i == _terpilih;
    final t = _tab[i];
    final warna = aktif ? AppColors.hijauGelap : AppColors.teksSekunder;
    return Expanded(
      child: Semantics(
        button: true,
        selected: aktif,
        label: t.nama,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => setState(() => _terpilih = i),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 12, 4, 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(t.ikon, size: 26, color: warna),
                const SizedBox(height: 4),
                Text(
                  t.nama,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: aktif ? FontWeight.w800 : FontWeight.w600,
                    color: warna,
                  ),
                ),
                const SizedBox(height: 6),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  width: aktif ? 34 : 0,
                  height: 3.5,
                  decoration: BoxDecoration(
                    color: AppColors.hijauSedang,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

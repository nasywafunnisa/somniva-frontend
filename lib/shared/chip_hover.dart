import 'package:flutter/material.dart';
import '../core/app_colors.dart';

/// Chip pilihan berbentuk pil dengan efek hover (web).
/// - Belum dipilih: saat di-hover latar jadi hijau pastel dan tepi hijau sedang.
/// - Sedang dipilih: warnanya tetap, hanya bayangan lembut yang muncul.
/// Semua warna dari palet Somniva, jadi tetap jelas di mode gelap.
/// Warna teks diatur pemanggil lewat [child] (tidak berubah saat hover).
class ChipHover extends StatefulWidget {
  final bool aktif;
  final VoidCallback onTap;
  final EdgeInsets padding;
  final Widget child;

  const ChipHover({
    super.key,
    required this.aktif,
    required this.onTap,
    required this.padding,
    required this.child,
  });

  @override
  State<ChipHover> createState() => _ChipHoverState();
}

class _ChipHoverState extends State<ChipHover> {
  static const double _tepi = 1.4;
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final aktif = widget.aktif;
    final Color isi = aktif
        ? AppColors.hijauTua
        : (_hover ? AppColors.hijauPastel : AppColors.hijauMuda);
    final Color garis = aktif
        ? AppColors.hijauTua
        : (_hover ? AppColors.hijauSedang : AppColors.hijauPastel);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          // Tepi 1.4 px dikurangi dari padding supaya ukuran chip tetap.
          padding: widget.padding - const EdgeInsets.all(_tepi),
          decoration: BoxDecoration(
            color: isi,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: garis, width: _tepi),
            boxShadow: aktif && _hover
                ? const [
                    BoxShadow(
                      color: Color(0x402F3A2B),
                      blurRadius: 14,
                      offset: Offset(0, 5),
                    ),
                  ]
                : const [],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

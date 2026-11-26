import 'package:flutter/material.dart';

/// Efek hover untuk elemen yang bisa diklik (web): naik sedikit dan
/// bayangan menguat. Di HP (tanpa mouse) tidak ada efek apa pun.
/// Warna bayangan memakai hijauGelap transparan, jadi tetap aman di mode gelap.
class HoverAngkat extends StatefulWidget {
  final Widget child;
  final double radius;
  final double naik;

  const HoverAngkat({
    super.key,
    required this.child,
    this.radius = 24,
    this.naik = 4,
  });

  @override
  State<HoverAngkat> createState() => _HoverAngkatState();
}

class _HoverAngkatState extends State<HoverAngkat> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(0, _hover ? -widget.naik : 0, 0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.radius),
          boxShadow: [
            BoxShadow(
              color: Color(_hover ? 0x302F3A2B : 0x002F3A2B),
              blurRadius: _hover ? 26 : 8,
              offset: Offset(0, _hover ? 12 : 2),
            ),
          ],
        ),
        child: widget.child,
      ),
    );
  }
}

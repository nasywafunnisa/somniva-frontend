import 'package:flutter/material.dart';
import '../core/store_tema.dart';

/// Warna pesan galat yang tetap terbaca di mode terang maupun gelap.
///
/// Mode gelap bekerja dengan filter yang membalik warna layar, sehingga
/// merah terang menjadi hitam. Karena itu di mode gelap dipakai warna
/// masukan khusus yang setelah difilter tampil hijau aksen mode gelap (BCD2AE), senada palet.
class WarnaGalat {
  static const Color _terang = Color(0xFFB3563F);
  static const Color _gelap = Color(0xFF2C3B0D);

  static Color dari(BuildContext context) {
    final gelap = StoreTema.instance
        .gelapSekarang(MediaQuery.platformBrightnessOf(context));
    return gelap ? _gelap : _terang;
  }
}

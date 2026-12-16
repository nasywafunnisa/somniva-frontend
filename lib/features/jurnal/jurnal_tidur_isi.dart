import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/entri_tidur.dart';
import '../../core/format_tanggal.dart';
import '../../core/store_tidur.dart';
import '../../shared/tombol_somniva.dart';
import '../../shared/util.dart';
import 'dialog_layar_sebelum_tidur.dart';
import 'kartu_jam_tidur.dart';
import 'kartu_kebiasaan.dart';
import 'kartu_suasana_stres.dart';

/// Lebar minimal untuk susunan dua kolom (web).
const double _lebarMinimalDuaKolom = 900;

/// Isi halaman Jurnal Tidur (desain: Mobile App UI 04).
/// Dipakai di tab Jurnal (HP) dan halaman "Catat tidur" (web).
///
/// Widget ini memegang entri yang sedang diisi dan menyimpannya; tiap kartu
/// hanya menampilkan dan melaporkan perubahan.
class JurnalTidurIsi extends StatefulWidget {
  /// Dipanggil setelah jurnal disimpan.
  final VoidCallback? setelahSimpan;
  const JurnalTidurIsi({super.key, this.setelahSimpan});

  @override
  State<JurnalTidurIsi> createState() => _JurnalTidurIsiState();
}

class _JurnalTidurIsiState extends State<JurnalTidurIsi> {
  late EntriTidur _e;
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    _e = StoreTidur.instance.entri;
  }

  void _ubahEntri(EntriTidur baru) => setState(() => _e = baru);

  Future<void> _ubahTidur() async {
    final h = await pilihJam(context, _e.tidur, judul: 'Waktu tidur');
    if (h != null) _ubahEntri(_e.salin(tidur: h));
  }

  Future<void> _ubahBangun() async {
    final h = await pilihJam(context, _e.bangun, judul: 'Waktu bangun');
    if (h != null) _ubahEntri(_e.salin(bangun: h));
  }

  Future<void> _ubahKafeinJam() async {
    if (_e.kafein == 0) return;
    final h = await pilihJam(context, _e.kafeinTerakhir,
        judul: 'Kafein terakhir diminum');
    if (h != null) _ubahEntri(_e.salin(kafeinTerakhir: h));
  }

  Future<void> _ubahGadget() async {
    final hasil = await tampilkanDialogLayar(
      context,
      menitAwal: _e.gadgetMenit,
    );
    if (hasil != null) _ubahEntri(_e.salin(gadgetMenit: hasil));
  }

  /// Menyimpan entri ke [StoreTidur], lalu menampilkan hasilnya di snackbar.
  Future<void> _simpan() async {
    if (_menyimpan) return;
    setState(() => _menyimpan = true);
    final galat = await StoreTidur.instance.simpan(_e);
    if (!mounted) return;
    setState(() => _menyimpan = false);
    if (galat != null) {
      _tampilkanPesan('Jurnal belum tersimpan. $galat');
      return;
    }
    _tampilkanPesan(_pesanBerhasil());
    widget.setelahSimpan?.call();
  }

  /// Pesan setelah simpan. Kalau izin "Simpan riwayat tidur" mati, skor tetap
  /// muncul tetapi catatan tidak disimpan di server.
  String _pesanBerhasil() {
    final skor = StoreTidur.instance.skor;
    final label = FormatTanggal.labelSkor(skor).toLowerCase();
    if (StoreTidur.instance.terakhirTersimpan) {
      return 'Jurnal tersimpan. Sleep Score kamu $label: $skor.';
    }
    return 'Sleep Score kamu $label: $skor. Catatan ini tidak disimpan karena "Simpan riwayat tidur" dimatikan.';
  }

  void _tampilkanPesan(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final tombol = TombolUtama(
          teks: 'Simpan & lihat Sleep Score',
          onTap: _simpan,
        );
        if (box.maxWidth >= _lebarMinimalDuaKolom) return _layoutWeb(tombol);
        return _layoutHp(tombol);
      },
    );
  }

  /// Web: tombol ikut tergulir, tepat di bawah kartu.
  Widget _layoutWeb(Widget tombol) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(0, 22, 0, 28),
      child: _isiLebar(tombol),
    );
  }

  /// HP: isi bisa digulir, tombol Simpan menempel di bawah.
  Widget _layoutHp(Widget tombol) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
            child: _isiSempit(),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 16),
          child: tombol,
        ),
      ],
    );
  }

  /// Tanggal dan judul halaman.
  Widget _kepala() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          FormatTanggal.panjang(DateTime.now(), tahun: false),
          style: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w500,
            color: AppColors.teksSekunder,
          ),
        ),
        const SizedBox(height: 2),
        const Text(
          'Jurnal Tidur',
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            color: AppColors.hijauGelap,
          ),
        ),
      ],
    );
  }

  Widget _kartuTidur() {
    return KartuJamTidur(
      label: 'Waktu tidur',
      nilai: EntriTidur.formatJam(_e.tidur),
      onTap: _ubahTidur,
    );
  }

  Widget _kartuBangun() {
    return KartuJamTidur(
      label: 'Waktu bangun',
      nilai: EntriTidur.formatJam(_e.bangun),
      onTap: _ubahBangun,
    );
  }

  Widget _kartuKebiasaan() {
    return KartuKebiasaan(
      entri: _e,
      onUbah: _ubahEntri,
      onUbahJamKafein: _ubahKafeinJam,
      onUbahLayar: _ubahGadget,
    );
  }

  /// Susunan satu kolom (HP dan jendela sempit).
  Widget _isiSempit() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _kepala(),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _kartuTidur()),
            const SizedBox(width: 14),
            Expanded(child: _kartuBangun()),
          ],
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            'Lama tidur ${_e.durasiTeks}',
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppColors.teksSekunder,
            ),
          ),
        ),
        const SizedBox(height: 10),
        KartuSuasanaStres(entri: _e, onUbah: _ubahEntri),
        const SizedBox(height: 14),
        _kartuKebiasaan(),
      ],
    );
  }

  /// Susunan dua kolom (web, layar lebar).
  Widget _isiLebar(Widget tombol) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _kepala(),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(child: _kartuTidur()),
            const SizedBox(width: 18),
            Expanded(child: _kartuBangun()),
            const SizedBox(width: 18),
            Expanded(child: KartuLamaTidur(durasi: _e.durasiTeks)),
          ],
        ),
        const SizedBox(height: 18),
        // Dua kartu dipaksa sama tinggi supaya tepi bawahnya rata.
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: KartuSuasanaStres(
                  entri: _e,
                  onUbah: _ubahEntri,
                  sebaris: true,
                ),
              ),
              const SizedBox(width: 18),
              Expanded(child: _kartuKebiasaan()),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Align(
          alignment: Alignment.centerRight,
          child: SizedBox(width: 340, child: tombol),
        ),
      ],
    );
  }
}

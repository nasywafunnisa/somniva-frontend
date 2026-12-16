import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/servis_auth.dart';
import '../../shared/kolom_teks_somniva.dart';
import '../../shared/tombol_somniva.dart';

/// Panjang minimal kata sandi baru. Harus sama dengan aturan di server
/// (GantiSandiRequest).
const int _minSandi = 8;

/// Membuka dialog "Ganti kata sandi". Kalau berhasil, menampilkan pesan
/// bahwa sesi di perangkat lain ikut berakhir.
Future<void> tampilkanGantiSandi(BuildContext context) async {
  final berhasil = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const _DialogGantiSandi(),
  );
  if (berhasil != true || !context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      behavior: SnackBarBehavior.floating,
      content: Text(
        'Kata sandi diganti. Perangkat lain akan diminta masuk lagi.',
      ),
    ),
  );
}

class _DialogGantiSandi extends StatefulWidget {
  const _DialogGantiSandi();

  @override
  State<_DialogGantiSandi> createState() => _DialogGantiSandiState();
}

class _DialogGantiSandiState extends State<_DialogGantiSandi> {
  final _kunci = GlobalKey<FormState>();
  final _lama = TextEditingController();
  final _baru = TextEditingController();
  final _ulang = TextEditingController();
  bool _lihat = false;
  bool _sibuk = false;
  String? _galat;

  @override
  void dispose() {
    _lama.dispose();
    _baru.dispose();
    _ulang.dispose();
    super.dispose();
  }

  /// Mengirim ke server. Dialog ditutup hanya kalau berhasil; kalau gagal,
  /// pesan server (misalnya "Kata sandi lama belum cocok.") tampil di dialog.
  Future<void> _simpan() async {
    if (_sibuk || !_kunci.currentState!.validate()) return;
    setState(() {
      _sibuk = true;
      _galat = null;
    });
    final galat = await ServisAuth.instance.gantiSandi(
      lama: _lama.text,
      baru: _baru.text,
      konfirmasi: _ulang.text,
    );
    if (!mounted) return;
    if (galat == null) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _sibuk = false;
      _galat = galat;
    });
  }

  Widget _ikonLihat() {
    return IconButton(
      tooltip: _lihat ? 'Sembunyikan kata sandi' : 'Tampilkan kata sandi',
      onPressed: () => setState(() => _lihat = !_lihat),
      icon: Icon(
        _lihat ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        color: AppColors.teksSekunder,
        size: 22,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 24, 28, 28),
          child: Form(
            key: _kunci,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Ganti kata sandi',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.hijauGelap,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Tutup',
                      onPressed:
                          _sibuk ? null : () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded,
                          color: AppColors.teksSekunder),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Setelah diganti, perangkat lain yang masih masuk dengan '
                  'akun ini akan diminta masuk lagi.',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w500,
                    height: 1.45,
                    color: AppColors.teksSekunder,
                  ),
                ),
                const SizedBox(height: 18),
                KolomTeks(
                  label: 'Kata sandi lama',
                  controller: _lama,
                  hint: 'Masukkan kata sandi lama',
                  sembunyikan: !_lihat,
                  aksi: TextInputAction.next,
                  ikonKanan: _ikonLihat(),
                  validator: (v) => (v == null || v.isEmpty)
                      ? 'Kata sandi lama wajib diisi.'
                      : null,
                ),
                const SizedBox(height: 14),
                KolomTeks(
                  label: 'Kata sandi baru',
                  controller: _baru,
                  hint: 'Minimal $_minSandi karakter',
                  sembunyikan: !_lihat,
                  aksi: TextInputAction.next,
                  ikonKanan: _ikonLihat(),
                  validator: (v) {
                    if (v == null || v.isEmpty) {
                      return 'Kata sandi baru wajib diisi.';
                    }
                    if (v.length < _minSandi) {
                      return 'Minimal $_minSandi karakter.';
                    }
                    if (v == _lama.text) {
                      return 'Harus berbeda dari kata sandi lama.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                KolomTeks(
                  label: 'Ulangi kata sandi baru',
                  controller: _ulang,
                  hint: 'Ketik ulang kata sandi baru',
                  sembunyikan: !_lihat,
                  aksi: TextInputAction.done,
                  onSubmitted: (_) => _simpan(),
                  ikonKanan: _ikonLihat(),
                  validator: (v) =>
                      v == _baru.text ? null : 'Konfirmasi belum sama.',
                ),
                if (_galat != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _galat!,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.hijauGelap,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                if (_sibuk)
                  const Center(
                    child: SizedBox(
                      width: 26,
                      height: 26,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        color: AppColors.hijauTua,
                      ),
                    ),
                  )
                else
                  TombolUtama(teks: 'Simpan kata sandi', onTap: _simpan),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

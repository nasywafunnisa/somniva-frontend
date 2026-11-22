import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/servis_auth.dart';
import '../../core/store_profil.dart';
import '../../core/validator.dart';
import '../../shared/kolom_teks_somniva.dart';
import '../../shared/tombol_somniva.dart';
import '../beranda/beranda_page.dart';

/// Alur "Lanjutkan dengan Google" (SIMULASI).
///
/// Belum terhubung ke Google. Pengguna mengisi nama dan email untuk mencoba
/// alurnya, lalu masuk ke Beranda. Nanti diganti login Google sungguhan.
Future<void> masukDenganGoogle(BuildContext context) async {
  final hasil = await showDialog<({String nama, String email})>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const _DialogGoogle(),
  );
  if (hasil == null || !context.mounted) return;

  StoreProfil.instance.simpanProfil(nama: hasil.nama, email: hasil.email);
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const BerandaPage()),
    (route) => false,
  );
}

class _DialogGoogle extends StatefulWidget {
  const _DialogGoogle();

  @override
  State<_DialogGoogle> createState() => _DialogGoogleState();
}

class _DialogGoogleState extends State<_DialogGoogle> {
  final _kunci = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _email = TextEditingController();
  bool _sibuk = false;

  @override
  void dispose() {
    _nama.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _lanjut() async {
    if (_sibuk || !_kunci.currentState!.validate()) return;
    setState(() => _sibuk = true);
    await ServisAuth.instance.masukGoogle(_email.text.trim());
    if (!mounted) return;
    Navigator.of(context).pop((
      nama: _nama.text.trim(),
      email: _email.text.trim(),
    ));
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
                        'Lanjutkan dengan Google',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.hijauGelap,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed:
                          _sibuk ? null : () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded,
                          color: AppColors.teksSekunder),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.krim,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Text(
                    'Mode contoh: Somniva belum terhubung ke Google. '
                    'Isi nama dan email untuk mencoba alurnya.',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                      color: AppColors.hijauGelap,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                KolomTeks(
                  label: 'Nama',
                  controller: _nama,
                  hint: 'Nama lengkapmu',
                  aksi: TextInputAction.next,
                  validator: Validator.nama,
                ),
                const SizedBox(height: 14),
                KolomTeks(
                  label: 'Email Google',
                  controller: _email,
                  hint: 'nama@gmail.com',
                  jenisKeyboard: TextInputType.emailAddress,
                  aksi: TextInputAction.done,
                  onSubmitted: (_) => _lanjut(),
                  validator: Validator.email,
                ),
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
                  TombolUtama(teks: 'Lanjutkan', onTap: _lanjut),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

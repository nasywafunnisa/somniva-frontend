import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/servis_auth.dart';
import '../../core/validator.dart';
import '../../shared/kolom_teks_somniva.dart';
import '../../shared/tombol_somniva.dart';
import '../beranda/beranda_page.dart';
import 'dialog_lupa_sandi.dart';

/// Isian Login: email, kata sandi, tombol Masuk.
/// Dipakai oleh tampilan web dan tampilan HP.
class FormLogin extends StatefulWidget {
  /// Web menampilkan kotak "Ingat saya", HP tidak.
  final bool tampilIngatSaya;

  /// Web: "Lupa kata sandi?" bergaris bawah.
  final bool garisBawah;

  /// Widget di bawah tombol Masuk (catatan kaki, dll).
  final Widget penutup;

  const FormLogin({
    super.key,
    required this.tampilIngatSaya,
    required this.garisBawah,
    required this.penutup,
  });

  @override
  State<FormLogin> createState() => _FormLoginState();
}

class _FormLoginState extends State<FormLogin> {
  final _kunci = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _sandi = TextEditingController();
  bool _lihatSandi = false;
  bool _ingat = true;
  bool _sibuk = false;

  @override
  void dispose() {
    _email.dispose();
    _sandi.dispose();
    super.dispose();
  }

  Future<void> _masuk() async {
    if (_sibuk || !_kunci.currentState!.validate()) return;
    setState(() => _sibuk = true);
    try {
      await ServisAuth.instance.masuk(_email.text.trim(), _sandi.text);
    } on GalatAuth catch (e) {
      if (!mounted) return;
      setState(() => _sibuk = false);
      _segera(e.pesan);
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const BerandaPage()),
      (route) => false,
    );
  }

  void _segera(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _lupaSandi() async {
    final email =
        await tampilkanLupaSandi(context, emailAwal: _email.text.trim());
    if (email == null || !mounted) return;
    _email.text = email;
    _sandi.clear();
    _segera(
        'Kata sandi berhasil diubah. Silakan masuk dengan kata sandi baru.');
  }

  @override
  Widget build(BuildContext context) {
    final lupa = TextButton(
      onPressed: _lupaSandi,
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: const Size(0, 32),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        foregroundColor: AppColors.hijauGelap,
      ),
      child: Text(
        'Lupa kata sandi?',
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          decoration: widget.garisBawah
              ? TextDecoration.underline
              : TextDecoration.none,
        ),
      ),
    );

    return Form(
      key: _kunci,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KolomTeks(
            label: 'Email',
            controller: _email,
            hint: 'nama@email.com',
            jenisKeyboard: TextInputType.emailAddress,
            aksi: TextInputAction.next,
            validator: Validator.email,
          ),
          const SizedBox(height: 16),
          KolomTeks(
            label: 'Kata sandi',
            controller: _sandi,
            hint: 'Masukkan kata sandi',
            sembunyikan: !_lihatSandi,
            aksi: TextInputAction.done,
            onSubmitted: (_) => _masuk(),
            validator: Validator.sandiMasuk,
            ikonKanan: IconButton(
              onPressed: () => setState(() => _lihatSandi = !_lihatSandi),
              tooltip: _lihatSandi
                  ? 'Sembunyikan kata sandi'
                  : 'Tampilkan kata sandi',
              icon: Icon(
                _lihatSandi
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: AppColors.teksSekunder,
                size: 22,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: widget.tampilIngatSaya
                ? MainAxisAlignment.spaceBetween
                : MainAxisAlignment.end,
            children: [
              if (widget.tampilIngatSaya)
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => setState(() => _ingat = !_ingat),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: Checkbox(
                          value: _ingat,
                          onChanged: (v) => setState(() => _ingat = v ?? false),
                          activeColor: AppColors.hijauTua,
                          side: const BorderSide(
                            color: AppColors.hijauSedang,
                            width: 1.4,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Ingat saya',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.teksSekunder,
                        ),
                      ),
                    ],
                  ),
                ),
              lupa,
            ],
          ),
          const SizedBox(height: 16),
          if (_sibuk)
            const SizedBox(
              height: 54,
              child: Center(
                child: SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: AppColors.hijauTua,
                  ),
                ),
              ),
            )
          else
            TombolUtama(teks: 'Masuk', onTap: _masuk),
          widget.penutup,
        ],
      ),
    );
  }
}

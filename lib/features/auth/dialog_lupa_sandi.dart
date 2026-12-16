import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/servis_auth.dart';
import '../../core/validator.dart';
import '../../shared/kolom_teks_somniva.dart';
import '../../shared/tombol_somniva.dart';

/// Membuka dialog "Lupa kata sandi" (3 langkah: email, kode, kata sandi baru).
/// Mengembalikan email yang kata sandinya diganti, atau null kalau dibatalkan.
Future<String?> tampilkanLupaSandi(BuildContext context,
    {String emailAwal = ''}) {
  return showDialog<String>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _DialogLupaSandi(emailAwal: emailAwal),
  );
}

class _DialogLupaSandi extends StatefulWidget {
  final String emailAwal;
  const _DialogLupaSandi({required this.emailAwal});

  @override
  State<_DialogLupaSandi> createState() => _DialogLupaSandiState();
}

class _DialogLupaSandiState extends State<_DialogLupaSandi> {
  int _langkah = 0; // 0 email, 1 kode, 2 kata sandi baru
  bool _sibuk = false;
  bool _lihat = false;
  String? _galat;
  String? _kodeUji; // hanya ada di server mode pengembangan

  final _kunci0 = GlobalKey<FormState>();
  final _kunci1 = GlobalKey<FormState>();
  final _kunci2 = GlobalKey<FormState>();
  late final TextEditingController _email;
  final _kode = TextEditingController();
  final _sandi = TextEditingController();
  final _ulang = TextEditingController();

  @override
  void initState() {
    super.initState();
    _email = TextEditingController(text: widget.emailAwal);
  }

  @override
  void dispose() {
    _email.dispose();
    _kode.dispose();
    _sandi.dispose();
    _ulang.dispose();
    super.dispose();
  }

  Future<void> _kirimKode() async {
    if (_sibuk || !_kunci0.currentState!.validate()) return;
    setState(() {
      _sibuk = true;
      _galat = null;
    });
    try {
      _kodeUji = await ServisAuth.instance.kirimKodeReset(_email.text.trim());
    } on GalatAuth catch (e) {
      if (!mounted) return;
      setState(() {
        _sibuk = false;
        _galat = e.pesan;
      });
      return;
    }
    if (!mounted) return;
    setState(() {
      _sibuk = false;
      _langkah = 1;
    });
  }

  Future<void> _cekKode() async {
    if (_sibuk || !_kunci1.currentState!.validate()) return;
    setState(() {
      _sibuk = true;
      _galat = null;
    });
    bool ok;
    try {
      ok = await ServisAuth.instance.cekKode(_email.text, _kode.text);
    } on GalatAuth catch (e) {
      if (!mounted) return;
      setState(() {
        _sibuk = false;
        _galat = e.pesan;
      });
      return;
    }
    if (!mounted) return;
    setState(() {
      _sibuk = false;
      if (ok) {
        _langkah = 2;
      } else {
        _galat =
            'Kode belum benar atau sudah kedaluwarsa. Periksa lagi kode 6 digit.';
      }
    });
  }

  Future<void> _simpanSandi() async {
    if (_sibuk || !_kunci2.currentState!.validate()) return;
    setState(() {
      _sibuk = true;
      _galat = null;
    });
    try {
      await ServisAuth.instance
          .aturSandiBaru(_email.text.trim(), _kode.text.trim(), _sandi.text);
    } on GalatAuth catch (e) {
      if (!mounted) return;
      setState(() {
        _sibuk = false;
        _galat = e.pesan;
      });
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pop(_email.text.trim());
  }

  String get _judul {
    switch (_langkah) {
      case 0:
        return 'Lupa kata sandi';
      case 1:
        return 'Masukkan kode';
      default:
        return 'Buat kata sandi baru';
    }
  }

  String get _keterangan {
    switch (_langkah) {
      case 0:
        return 'Masukkan email akunmu. Kami akan mengirim kode untuk mengatur ulang kata sandi.';
      case 1:
        return 'Kode 6 digit dikirim ke ${_email.text.trim()}.';
      default:
        return 'Pilih kata sandi baru, minimal ${Validator.minSandi} karakter.';
    }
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _judul,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.hijauGelap,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed:
                        _sibuk ? null : () => Navigator.of(context).pop(),
                    tooltip: 'Tutup',
                    icon: const Icon(Icons.close_rounded,
                        color: AppColors.teksSekunder),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              _Langkah(aktif: _langkah),
              const SizedBox(height: 14),
              Text(
                _keterangan,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w500,
                  height: 1.45,
                  color: AppColors.teksSekunder,
                ),
              ),
              const SizedBox(height: 18),
              if (_langkah == 0) _langkahEmail(),
              if (_langkah == 1) _langkahKode(),
              if (_langkah == 2) _langkahSandi(),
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
                TombolUtama(
                  teks: _langkah == 0
                      ? 'Kirim kode'
                      : (_langkah == 1 ? 'Verifikasi' : 'Simpan kata sandi'),
                  onTap: _langkah == 0
                      ? _kirimKode
                      : (_langkah == 1 ? _cekKode : _simpanSandi),
                ),
              if (_langkah == 1 && !_sibuk) ...[
                const SizedBox(height: 6),
                TextButton(
                  onPressed: () async {
                    try {
                      _kodeUji =
                          await ServisAuth.instance.kirimKodeReset(_email.text);
                    } on GalatAuth catch (e) {
                      if (!mounted) return;
                      setState(() => _galat = e.pesan);
                      return;
                    }
                    if (!mounted) return;
                    setState(() => _galat = 'Kode dikirim ulang.');
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.hijauGelap,
                  ),
                  child: const Text(
                    'Kirim ulang kode',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _langkahEmail() {
    return Form(
      key: _kunci0,
      child: KolomTeks(
        label: 'Email',
        controller: _email,
        hint: 'nama@email.com',
        jenisKeyboard: TextInputType.emailAddress,
        aksi: TextInputAction.done,
        onSubmitted: (_) => _kirimKode(),
        validator: Validator.email,
      ),
    );
  }

  Widget _langkahKode() {
    return Form(
      key: _kunci1,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_kodeUji != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.krim,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                'Mode pengembangan: email belum benar-benar dikirim. '
                'Kode kamu: $_kodeUji.',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                  color: AppColors.hijauGelap,
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],
          KolomTeks(
            label: 'Kode verifikasi',
            controller: _kode,
            hint: '6 digit',
            jenisKeyboard: TextInputType.number,
            aksi: TextInputAction.done,
            onSubmitted: (_) => _cekKode(),
            validator: (v) {
              final t = (v ?? '').trim();
              if (t.isEmpty) return 'Kode wajib diisi';
              if (!RegExp(r'^\d{6}$').hasMatch(t)) {
                return 'Kode terdiri dari 6 digit';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _langkahSandi() {
    return Form(
      key: _kunci2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KolomTeks(
            label: 'Kata sandi baru',
            controller: _sandi,
            hint: 'Minimal ${Validator.minSandi} karakter',
            sembunyikan: !_lihat,
            aksi: TextInputAction.next,
            validator: Validator.sandi,
            ikonKanan: IconButton(
              onPressed: () => setState(() => _lihat = !_lihat),
              tooltip:
                  _lihat ? 'Sembunyikan kata sandi' : 'Tampilkan kata sandi',
              icon: Icon(
                _lihat
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: AppColors.teksSekunder,
                size: 22,
              ),
            ),
          ),
          const SizedBox(height: 14),
          KolomTeks(
            label: 'Ulangi kata sandi',
            controller: _ulang,
            hint: 'Ketik ulang kata sandi baru',
            sembunyikan: !_lihat,
            aksi: TextInputAction.done,
            onSubmitted: (_) => _simpanSandi(),
            validator: (v) {
              if ((v ?? '').isEmpty) return 'Ulangi kata sandi baru';
              if (v != _sandi.text) return 'Kata sandi tidak sama';
              return null;
            },
          ),
        ],
      ),
    );
  }
}

/// Tiga titik penanda langkah.
class _Langkah extends StatelessWidget {
  final int aktif;
  const _Langkah({required this.aktif});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < 3; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: i == aktif ? 26 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i <= aktif ? AppColors.hijauTua : AppColors.hijauPastel,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ],
    );
  }
}

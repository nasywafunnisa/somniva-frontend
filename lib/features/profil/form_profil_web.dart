import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/entri_tidur.dart';
import '../../core/store_profil.dart';
import '../../core/validator.dart';
import '../../shared/kolom_teks_somniva.dart';
import '../../shared/saklar_somniva.dart';
import '../../shared/util.dart';
import 'bagian_profil.dart';

/// Formulir Profil & target tidur untuk WEB.
/// - Nama | Email dan Jam bangun | Target tidur berdampingan ([dua] = true).
/// - Tombol Simpan baru aktif setelah ada perubahan; "Batalkan" mengembalikan.
/// - Pesan "Periksa kolom yang ditandai" muncul kalau ada isian yang salah.
/// Versi HP tetap memakai FormProfil di bagian_profil.dart.
class FormProfilWeb extends StatefulWidget {
  final bool dua;
  const FormProfilWeb({super.key, this.dua = true});

  @override
  State<FormProfilWeb> createState() => _FormProfilWebState();
}

class _FormProfilWebState extends State<FormProfilWeb> {
  final _kunci = GlobalKey<FormState>();
  late final TextEditingController _nama;
  late final TextEditingController _email;
  late int _bangun;
  late int _target;
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    final p = StoreProfil.instance;
    _nama = TextEditingController(text: p.nama)..addListener(_ubah);
    _email = TextEditingController(text: p.email)..addListener(_ubah);
    _bangun = p.bangunMenit;
    _target = p.targetJam;
  }

  @override
  void dispose() {
    _nama.dispose();
    _email.dispose();
    super.dispose();
  }

  void _ubah() => setState(() {});

  bool get _berubah {
    final p = StoreProfil.instance;
    return _nama.text.trim() != p.nama ||
        _email.text.trim() != p.email ||
        _bangun != p.bangunMenit ||
        _target != p.targetJam;
  }

  bool get _salah =>
      Validator.nama(_nama.text) != null ||
      Validator.email(_email.text) != null;

  String get _jamTeks => EntriTidur.formatJam(
      TimeOfDay(hour: _bangun ~/ 60, minute: _bangun % 60));

  Future<void> _pilihBangun() async {
    final t = await pilihJam(
      context,
      TimeOfDay(hour: _bangun ~/ 60, minute: _bangun % 60),
      judul: 'Jam bangun',
    );
    if (t != null) setState(() => _bangun = t.hour * 60 + t.minute);
  }

  Future<void> _simpan() async {
    if (_menyimpan || !_kunci.currentState!.validate()) return;
    setState(() => _menyimpan = true);
    final galat = await StoreProfil.instance.simpanKeServer(
      nama: _nama.text,
      email: _email.text,
      bangunMenit: _bangun,
      targetJam: _target,
    );
    if (!mounted) return;
    setState(() => _menyimpan = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(
          galat == null ? 'Perubahan disimpan.' : 'Belum tersimpan. $galat',
        ),
      ),
    );
  }

  void _batalkan() {
    final p = StoreProfil.instance;
    _nama.text = p.nama;
    _email.text = p.email;
    _kunci.currentState?.reset();
    setState(() {
      _bangun = p.bangunMenit;
      _target = p.targetJam;
    });
  }

  Widget _berdampingan(Widget a, Widget b) {
    if (!widget.dua) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [a, const SizedBox(height: 14), b],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: a),
        const SizedBox(width: 22),
        Expanded(child: b),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final berubah = _berubah;

    return Form(
      key: _kunci,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _berdampingan(
            KolomTeks(
              label: 'Nama',
              controller: _nama,
              validator: Validator.nama,
              aksi: TextInputAction.next,
            ),
            KolomTeks(
              label: 'Email',
              controller: _email,
              jenisKeyboard: TextInputType.emailAddress,
              validator: Validator.email,
              aksi: TextInputAction.next,
            ),
          ),
          const SizedBox(height: 18),
          _berdampingan(_blokBangun(), _blokTarget()),
          const SizedBox(height: 22),
          Container(height: 1, color: AppColors.hijauMuda),
          const SizedBox(height: 22),
          Row(
            children: [
              SizedBox(
                height: 54,
                child: ElevatedButton(
                  onPressed: (berubah && !_menyimpan) ? _simpan : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.hijauTua,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.titikMati,
                    disabledForegroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(27),
                    ),
                  ),
                  child: Text(
                    _menyimpan ? 'Menyimpan…' : 'Simpan perubahan',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              if (berubah) ...[
                const SizedBox(width: 12),
                TextButton(
                  onPressed: _batalkan,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.teksSekunder,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 16),
                  ),
                  child: const Text(
                    'Batalkan',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: berubah && _salah
                      ? const Text(
                          'Periksa kolom yang ditandai',
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.teksSekunder,
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _blokBangun() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Jam bangun',
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
            color: AppColors.hijauGelap,
          ),
        ),
        const SizedBox(height: 8),
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: _pilihBangun,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.hijauPastel, width: 1.5),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _jamTeks,
                      style: const TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w500,
                        color: AppColors.hijauGelap,
                      ),
                    ),
                  ),
                  const Icon(Icons.schedule_rounded,
                      size: 20, color: AppColors.teksSekunder),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _blokTarget() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Target tidur',
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
            color: AppColors.hijauGelap,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(child: _chipTarget(7 + i)),
            ],
          ],
        ),
      ],
    );
  }

  Widget _chipTarget(int jam) {
    final aktif = jam == _target;
    return SizedBox(
      height: 56,
      child: Material(
        color: aktif ? AppColors.hijauTua : AppColors.krim,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: () => setState(() => _target = jam),
          child: Center(
            child: Text(
              '$jam jam',
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w600,
                color: aktif ? Colors.white : AppColors.hijauGelap,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tiga saklar izin data, dipisah garis tipis (web).
class DaftarIzinWeb extends StatelessWidget {
  const DaftarIzinWeb({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: StoreProfil.instance,
      builder: (context, _) {
        final p = StoreProfil.instance;
        final baris = <Widget>[
          _baris('Simpan riwayat tidur', 'Dipakai untuk grafik dan skor',
              p.simpanRiwayat, (v) => ubahIzinData(context, simpanRiwayat: v)),
          _baris(
              'Analisis korelasi',
              'Hubungan kebiasaan dan skor',
              p.analisisKorelasi,
              (v) => ubahIzinData(context, analisisKorelasi: v)),
          _baris(
              'Rekomendasi pribadi',
              'Waktu tidur dan program',
              p.rekomendasiPribadi,
              (v) => ubahIzinData(context, rekomendasiPribadi: v)),
        ];
        return Column(
          children: [
            for (var i = 0; i < baris.length; i++) ...[
              if (i > 0) Container(height: 1, color: AppColors.hijauMuda),
              baris[i],
            ],
          ],
        );
      },
    );
  }

  Widget _baris(
      String judul, String ket, bool nilai, ValueChanged<bool> onUbah) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  judul,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.hijauGelap,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  ket,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.teksSekunder,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SaklarSomniva(nilai: nilai, onUbah: onUbah),
        ],
      ),
    );
  }
}

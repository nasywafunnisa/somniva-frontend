import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Data jadwal yang dibutuhkan untuk membuat notifikasi. Dibuat terpisah dari
/// StorePengingat supaya servis ini tidak bergantung pada store.
class JadwalPengingat {
  final int tidurMenit;
  final int bangunMenit;
  final int windDownMenit;
  final bool windDown;
  final bool tidur;
  final bool alarm;

  /// Senin sampai Minggu (indeks 0 = Senin).
  final List<bool> hari;

  const JadwalPengingat({
    required this.tidurMenit,
    required this.bangunMenit,
    required this.windDownMenit,
    required this.windDown,
    required this.tidur,
    required this.alarm,
    required this.hari,
  });
}

/// Hasil upaya menjadwalkan notifikasi di HP.
enum HasilJadwal {
  /// Jadwal terpasang (atau tidak ada yang perlu dipasang).
  berhasil,

  /// Pengingat ada yang aktif, tapi izin notifikasi belum diberikan.
  izinDitolak,

  /// Platform ini tidak punya notifikasi terjadwal (web, atau bukan Android).
  tidakDidukung,

  /// Terjadi galat saat menyiapkan atau memasang jadwal.
  gagal,
}

/// Menjadwalkan notifikasi pengingat tidur di Android lewat
/// flutter_local_notifications. Semua pemanggilan aman di platform lain:
/// tidak melakukan apa-apa dan mengembalikan [HasilJadwal.tidakDidukung].
class ServisNotifikasi {
  ServisNotifikasi._();
  static final ServisNotifikasi instance = ServisNotifikasi._();

  static const String _ikon = '@mipmap/ic_launcher';
  static const String _zonaCadangan = 'Asia/Jakarta';
  static const int _menitSehari = 1440;

  // Nomor dasar tiap jenis; ditambah indeks hari (0 sampai 6) jadi id unik.
  static const int _idWindDown = 100;
  static const int _idTidur = 200;
  static const int _idAlarm = 300;

  static const AndroidNotificationDetails _detailTenang =
      AndroidNotificationDetails(
    'pengingat_tidur',
    'Pengingat tidur',
    channelDescription: 'Pengingat wind-down dan waktu tidur.',
    importance: Importance.high,
    priority: Priority.high,
  );

  static const AndroidNotificationDetails _detailBangun =
      AndroidNotificationDetails(
    'alarm_bangun',
    'Pengingat bangun',
    channelDescription: 'Pengingat waktu bangun.',
    importance: Importance.max,
    priority: Priority.max,
  );

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _siap = false;

  bool get _didukung =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Menyiapkan plugin dan zona waktu. Dipanggil sekali saat aplikasi mulai.
  /// Tidak melempar galat: kalau gagal, jadwal akan melapor [HasilJadwal.gagal].
  Future<void> siapkan() async {
    if (!_didukung || _siap) return;
    try {
      tz_data.initializeTimeZones();
      await _aturZonaWaktu();
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings(_ikon),
        ),
      );
      _siap = true;
    } catch (e) {
      debugPrint('Notifikasi tidak bisa disiapkan: $e');
    }
  }

  /// Memakai zona waktu perangkat supaya "21:30" berarti 21:30 waktu setempat
  /// (WIB, WITA, atau WIT). Kalau gagal dibaca, dipakai WIB.
  Future<void> _aturZonaWaktu() async {
    try {
      final zona = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zona.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation(_zonaCadangan));
    }
  }

  /// Mengganti seluruh jadwal lama dengan jadwal [j].
  ///
  /// Tiap pengingat aktif dibuat berulang mingguan pada hari yang dipilih.
  /// Kalau [mintaIzin] true dan izin belum ada, pengguna ditanya dulu.
  /// Dengan false (misalnya saat aplikasi baru dibuka) izin tidak diminta;
  /// tanpa izin, hasilnya [HasilJadwal.izinDitolak].
  Future<HasilJadwal> jadwalkan(
    JadwalPengingat j, {
    bool mintaIzin = true,
  }) async {
    if (!_didukung) return HasilJadwal.tidakDidukung;
    if (!_siap) return HasilJadwal.gagal;
    try {
      await _plugin.cancelAll();
      final adaYangAktif = j.windDown || j.tidur || j.alarm;
      if (!adaYangAktif || !j.hari.any((h) => h)) return HasilJadwal.berhasil;
      if (!await _izinDiberikan(minta: mintaIzin)) {
        return HasilJadwal.izinDitolak;
      }
      for (var h = 0; h < j.hari.length; h++) {
        if (!j.hari[h]) continue;
        if (j.windDown) {
          await _pasang(
            id: _idWindDown + h,
            hari: h,
            menit: j.windDownMenit,
            judul: 'Waktunya wind-down',
            isi: 'Matikan layar dan mulai rutinitas tenang supaya mudah tidur.',
            detail: _detailTenang,
          );
        }
        if (j.tidur) {
          await _pasang(
            id: _idTidur + h,
            hari: h,
            menit: j.tidurMenit,
            judul: 'Waktunya tidur',
            isi: 'Jam tidurmu sudah tiba. Selamat beristirahat.',
            detail: _detailTenang,
          );
        }
        if (j.alarm) {
          await _pasang(
            id: _idAlarm + h,
            hari: h,
            menit: j.bangunMenit,
            judul: 'Waktunya bangun',
            isi: 'Selamat pagi. Jangan lupa catat tidurmu di Somniva.',
            detail: _detailBangun,
          );
        }
      }
      return HasilJadwal.berhasil;
    } catch (e) {
      debugPrint('Jadwal notifikasi gagal dibuat: $e');
      return HasilJadwal.gagal;
    }
  }

  /// Menghapus semua jadwal. Dipakai saat keluar atau hapus akun, supaya
  /// pengingat akun lama tidak berbunyi untuk pengguna lain.
  Future<void> batalkanSemua() async {
    if (!_didukung || !_siap) return;
    try {
      await _plugin.cancelAll();
    } catch (e) {
      debugPrint('Jadwal notifikasi gagal dibatalkan: $e');
    }
  }

  /// true kalau notifikasi boleh tampil. Kalau belum dan [minta] true,
  /// munculkan dialog izin sistem (Android 13 ke atas).
  Future<bool> _izinDiberikan({required bool minta}) async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return false;
    if (await android.areNotificationsEnabled() ?? false) return true;
    if (!minta) return false;
    return await android.requestNotificationsPermission() ?? false;
  }

  /// Memasang satu notifikasi berulang mingguan.
  ///
  /// Mode "inexact" dipilih sengaja agar tidak butuh izin alarm tepat waktu;
  /// notifikasi bisa terlambat beberapa menit saat HP sedang hemat daya.
  Future<void> _pasang({
    required int id,
    required int hari,
    required int menit,
    required String judul,
    required String isi,
    required AndroidNotificationDetails detail,
  }) {
    return _plugin.zonedSchedule(
      id: id,
      title: judul,
      body: isi,
      scheduledDate: _berikutnya(hari, menit),
      notificationDetails: NotificationDetails(android: detail),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );
  }

  /// Kemunculan berikutnya dari hari [hari] (0 = Senin) pukul [menit]
  /// (menit sejak 00:00), selalu di masa depan.
  tz.TZDateTime _berikutnya(int hari, int menit) {
    final sekarang = tz.TZDateTime.now(tz.local);
    final m = menit % _menitSehari;
    var waktu = tz.TZDateTime(
      tz.local,
      sekarang.year,
      sekarang.month,
      sekarang.day,
      m ~/ 60,
      m % 60,
    );
    while (
        waktu.weekday != hari + DateTime.monday || !waktu.isAfter(sekarang)) {
      waktu = waktu.add(const Duration(days: 1));
    }
    return waktu;
  }
}

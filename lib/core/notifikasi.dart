import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'data.dart';

/// Pengingat lokal untuk agenda yang belum lewat dan belum dicentang.
class Notifikasi {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _siap = false;
  static Future<void> _antre = Future.value();

  static const _rincian = NotificationDetails(
    android: AndroidNotificationDetails(
      'jadwal_mpasi',
      'Pengingat jadwal',
      channelDescription: 'Pengingat jadwal MPASI dan vitamin',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  static Future<void> mulai() async {
    try {
      await _plugin.initialize(
          settings: const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')));
      _siap = true;
      await _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      data.addListener(sinkron);
      sinkron();
    } catch (e) {
      debugPrint('Notifikasi tidak aktif: $e');
    }
  }

  /// Menyusun ulang semua pengingat sesuai jadwal terbaru.
  static void sinkron() {
    if (!_siap) return;
    _antre = _antre.then((_) async {
      await _plugin.cancelAll();
      final batas = DateTime.now().add(const Duration(seconds: 5));
      final daftar = <(DateTime, Jadwal)>[];
      for (final j in data.jadwal.where((j) => !j.selesai)) {
        final bagian = j.jam.split(RegExp(r'[.:]'));
        final jam = int.tryParse(bagian.first), menit = int.tryParse(bagian.last);
        if (jam == null || menit == null) continue;
        final waktu = DateTime(j.tanggal.year, j.tanggal.month, j.tanggal.day, jam, menit);
        if (waktu.isAfter(batas)) daftar.add((waktu, j));
      }
      daftar.sort((a, b) => a.$1.compareTo(b.$1));
      // Android membatasi jumlah alarm, cukup yang terdekat.
      for (final (i, (waktu, j)) in daftar.take(50).indexed) {
        await _plugin.zonedSchedule(
          id: i,
          title: 'Waktunya ${j.kat}',
          body: j.menu,
          scheduledDate: tz.TZDateTime.from(waktu, tz.UTC),
          notificationDetails: _rincian,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    }).catchError((Object e) => debugPrint('Gagal menyusun pengingat: $e'));
  }

  static Future<void> tes() async {
    if (!_siap) return;
    await _plugin.show(id: 999, title: 'KawanMPASI', body: 'Notifikasi aktif.', notificationDetails: _rincian);
  }
}

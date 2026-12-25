import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter/foundation.dart';

class NotificationService {
  NotificationService._();

  static final _plugin = FlutterLocalNotificationsPlugin();

  static const int focusId = 1;
  static const int breakId = 2;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'pomodoro_timer',
      'Pomo Timer',
      channelDescription: 'Notifikasi fokus atau istirahat selesai',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  /// Dipanggil sekali saat aplikasi dibuka.
  static Future<void> init() async {
    tzdata.initializeTimeZones();

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );

    // Minta izin notifikasi (Android 13 ke atas)
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await android?.requestNotificationsPermission();
    // Izin alarm tepat waktu aktif
    final canExact = await android?.canScheduleExactNotifications() ?? true;
    if (!canExact) {
      await android?.requestExactAlarmsPermission();
    }

    // Bersihkan jadwal lama dari sesi sebelumnya
    await _plugin.cancelAll();
  }

  /// Jadwalkan notifikasi [after] dari sekarang.
  static Future<void> schedule({
    required int id,
    required Duration after,
    required String title,
    required String body,
  }) async {
    if (after <= Duration.zero) return;

    try {
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tz.TZDateTime.now(tz.UTC).add(after),
        notificationDetails: _details,
        // Prioritas tertinggi: tidak ditunda walau aplikasi di latar belakang
        androidScheduleMode: AndroidScheduleMode.alarmClock,
      );
    } catch (e) {
      debugPrint('Gagal menjadwalkan notifikasi: $e');
    }
  }

  static Future<void> cancel(int id) => _plugin.cancel(id: id);

  static Future<void> cancelAll() => _plugin.cancelAll();
}

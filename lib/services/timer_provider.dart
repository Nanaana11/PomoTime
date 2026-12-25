import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/session.dart';
import 'app_provider.dart';
import 'pomodoro_service.dart';
import 'notification_service.dart';

enum TimerPhase { focus, shortBreak, longBreak }

class TimerProvider extends ChangeNotifier {
  TimerProvider(this._app);

  final AppProvider _app;

  TimerPhase phase = TimerPhase.focus;
  int? courseId;
  bool isRunning = false;
  int completedFocusCount = 0;
  Duration remaining = const Duration(minutes: focusMinutes);

  DateTime? _startTime;
  DateTime? _endTime;
  Timer? _ticker;

  bool get isFocus => phase == TimerPhase.focus;

  /// Timer sedang dipakai mata kuliah lain
  bool isUsedByOther(int id) => courseId != null && courseId != id;

  Duration get phaseDuration {
    final minutes = switch (phase) {
      TimerPhase.focus => focusMinutes,
      TimerPhase.shortBreak => shortBreakMinutes,
      TimerPhase.longBreak => longBreakMinutes,
    };
    return Duration(minutes: minutes);
  }

  /// Mulai fase saat ini
  void start(int id) {
    if (isUsedByOther(id)) return;
    courseId = id;
    _beginPhase(DateTime.now());
    _scheduleNotifications();
  }

  /// Memulai fase saat ini, dihitung dari waktu [from].
  void _beginPhase(DateTime from) {
    _startTime = from;
    _endTime = from.add(phaseDuration);
    isRunning = true;

    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    _tick();
  }

  /// Dipanggil tiap detik: sisa waktu dihitung dari waktu selesai,
  /// sehingga tetap akurat walau aplikasi sempat di latar belakang.
  void _tick() {
    final left = _endTime!.difference(DateTime.now());
    if (left <= Duration.zero) {
      _finishPhase();
    } else {
      remaining = left;
      notifyListeners();
    }
  }

  /// Jadwalkan notifikasi akhir fokus dan akhir istirahat sekaligus,
  /// agar tetap muncul walau aplikasi di latar belakang.
  void _scheduleNotifications() {
    final now = DateTime.now();
    final focusEnd = _endTime!;
    final nextBreak = breakMinutes(completedFocusCount + 1);
    final breakEnd = focusEnd.add(Duration(minutes: nextBreak));

    NotificationService.schedule(
      id: NotificationService.focusId,
      after: focusEnd.difference(now),
      title: 'Sesi fokus selesai!',
      body: 'Istirahat $nextBreak menit dimulai.',
    );
    NotificationService.schedule(
      id: NotificationService.breakId,
      after: breakEnd.difference(now),
      title: 'Istirahat selesai!',
      body: 'Ayo mulai sesi fokus berikutnya.',
    );
  }

  Future<void> _finishPhase() async {
    _ticker?.cancel();
    isRunning = false;

    final finishedAt = _endTime!;
    final elapsed = finishedAt.difference(_startTime!);
    final wasFocus = isFocus;

    if (wasFocus) {
      completedFocusCount++;
      phase = breakMinutes(completedFocusCount) == longBreakMinutes
          ? TimerPhase.longBreak
          : TimerPhase.shortBreak;
      _beginPhase(finishedAt);
    } else {
      phase = TimerPhase.focus;
      remaining = phaseDuration;
      notifyListeners();
    }

    // Aturan bisnis: hanya sesi fokus yang selesai penuh yang disimpan
    if (wasFocus && isFocusCompleted(elapsed)) {
      await _app.addSession(
        Session(
          courseId: courseId!,
          durationMinutes: focusMinutes,
          completedAt: finishedAt,
        ),
      );
    }
  }

  /// Hentikan timer. Sesi yang belum selesai tidak disimpan.
  void stop() {
    NotificationService.cancelAll();
    _ticker?.cancel();
    isRunning = false;
    courseId = null;
    completedFocusCount = 0;
    phase = TimerPhase.focus;
    remaining = phaseDuration;
    notifyListeners();
  }

  /// Lewati istirahat dan kembali ke fase fokus.
  void skipBreak() {
    if (isFocus) return;
    NotificationService.cancel(NotificationService.breakId);
    _ticker?.cancel();
    isRunning = false;
    phase = TimerPhase.focus;
    remaining = phaseDuration;
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}

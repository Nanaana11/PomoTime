import '../models/session.dart';

// ===== ATURAN WAKTU POMODORO =====
const int focusMinutes = 25;
const int shortBreakMinutes = 5;
const int longBreakMinutes = 15;
const int sessionsBeforeLongBreak = 4;
const int defaultDailyTarget = 100;

// ===== FORMAT =====

/// Mengubah Duration menjadi teks mm:ss, misalnya 25:00.
/// Dibulatkan ke atas agar detik terakhir tampil 00:01, bukan 00:00.
String formatDuration(Duration duration) {
  final totalSeconds = (duration.inMilliseconds / 1000).ceil();
  final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
  final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}

// ===== TIMER =====

/// Durasi istirahat setelah sesi fokus ke-[completedFocusCount].
int breakMinutes(int completedFocusCount) {
  if (completedFocusCount > 0 &&
      completedFocusCount % sessionsBeforeLongBreak == 0) {
    return longBreakMinutes;
  }
  return shortBreakMinutes;
}

/// Sesi fokus hanya dihitung jika berjalan penuh.
bool isFocusCompleted(Duration elapsed) {
  return elapsed >= const Duration(minutes: focusMinutes);
}

// ===== STATISTIK =====

/// Mengambil tanggalnya saja
DateTime dateOnly(DateTime time) {
  return DateTime(time.year, time.month, time.day);
}

/// Hari Senin dari minggu yang memuat [day].
DateTime startOfWeek(DateTime day) {
  final d = dateOnly(day);
  return DateTime(d.year, d.month, d.day - (d.weekday - 1));
}

/// Nama hari singkat, contoh: Jum
String dayName(DateTime time) {
  const names = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
  return names[time.weekday - 1]; // weekday: 1 = Senin ... 7 = Minggu
}

/// Total menit dari daftar sesi
int totalMinutes(List<Session> sessions) {
  var total = 0;
  for (final session in sessions) {
    total += session.durationMinutes;
  }
  return total;
}

/// Total menit per tanggal
Map<DateTime, int> dailyTotals(List<Session> sessions) {
  final totals = <DateTime, int>{};
  for (final session in sessions) {
    final day = dateOnly(session.completedAt);
    totals[day] = (totals[day] ?? 0) + session.durationMinutes;
  }
  return totals;
}

/// Total menit hari ini
int todayMinutes(Map<DateTime, int> totals, DateTime today) {
  return totals[dateOnly(today)] ?? 0;
}

/// Total menit mingguan
int weekMinutes(Map<DateTime, int> totals, DateTime today) {
  final monday = startOfWeek(today);
  var total = 0;
  for (var i = 0; i < 7; i++) {
    final day = DateTime(monday.year, monday.month, monday.day + i);
    total += totals[day] ?? 0;
  }
  return total;
}

/// Jumlah hari berturut-turut yang mencapai target.
/// Hari ini belum selesai: jika hari ini belum capai target,
/// hitungan dimulai dari kemarin.
int calcStreak(Map<DateTime, int> totals, int target, DateTime today) {
  if (target <= 0) return 0;

  var day = dateOnly(today);
  if ((totals[day] ?? 0) < target) {
    day = DateTime(day.year, day.month, day.day - 1);
  }

  var streak = 0;
  while ((totals[day] ?? 0) >= target) {
    streak++;
    day = DateTime(day.year, day.month, day.day - 1);
  }
  return streak;
}

// ===== VALIDASI FORM =====
// Mengembalikan null jika valid atau pesan error jika tidak

String? validateCourseName(
  String? value,
  List<String> existingNames, {
  String? currentName,
}) {
  final name = value?.trim() ?? '';
  if (name.isEmpty) return 'Nama mata kuliah wajib diisi';
  if (name.length < 3) return 'Nama minimal 3 karakter';
  if (name.length > 50) return 'Nama maksimal 50 karakter';

  final lower = name.toLowerCase();
  final isDuplicate = existingNames.any(
    (existing) =>
        existing.toLowerCase() == lower &&
        existing.toLowerCase() != currentName?.toLowerCase(),
  );
  if (isDuplicate) return 'Mata kuliah ini sudah ada';

  return null;
}

String? validateSks(String? value) {
  final text = value?.trim() ?? '';
  // Jika sks kosong return null
  if (text.isEmpty) return null;
  final sks = int.tryParse(text);
  if (sks == null) return 'SKS harus berupa angka';
  if (sks < 1 || sks > 30) return 'SKS harus antara 1 dan 30';
  return null;
}

String? validateDailyTarget(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return 'Target wajib diisi';
  final target = int.tryParse(text);
  if (target == null) return 'Target harus berupa angka';
  if (target < 25 || target > 720) {
    return 'Target harus antara 25 dan 720 menit';
  }
  return null;
}

// ===== RIWAYAT =====

String _twoDigits(int n) => n.toString().padLeft(2, '0');

/// Contoh: 18/12/2026
String formatDate(DateTime time) {
  return '${_twoDigits(time.day)}/${_twoDigits(time.month)}/${time.year}';
}

/// Contoh: 18/12/2026 09:30
String formatDateTime(DateTime time) {
  return '${formatDate(time)} ${_twoDigits(time.hour)}:${_twoDigits(time.minute)}';
}

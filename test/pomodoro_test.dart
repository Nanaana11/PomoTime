import 'package:flutter_test/flutter_test.dart';
import 'package:pomotime/models/course.dart';
import 'package:pomotime/models/session.dart';
import 'package:pomotime/services/pomodoro_service.dart';

/// Membuat satu sesi fokus yang selesai pada [waktu].
Session sesi(DateTime waktu) {
  return Session(
    courseId: 1,
    durationMinutes: focusMinutes,
    completedAt: waktu,
  );
}

/// Membuat [jumlah] sesi pada tanggal [hari].
List<Session> sesiPadaHari(DateTime hari, int jumlah) {
  return List.generate(
    jumlah,
    (i) => sesi(hari.add(Duration(hours: 8, minutes: i * 30))),
  );
}

void main() {
  group('Format waktu', () {
    test('Duration ditampilkan sebagai mm:ss', () {
      expect(formatDuration(const Duration(minutes: 25)), '25:00');
      expect(formatDuration(const Duration(seconds: 61)), '01:01');
    });
    test('tanggal ditampilkan sebagai dd/MM/yyyy HH:mm', () {
      final waktu = DateTime(2026, 1, 5, 9, 7);
      expect(formatDate(waktu), '05/01/2026');
      expect(formatDateTime(waktu), '05/01/2026 09:07');
    });
    test('nama hari singkat', () {
      expect(dayName(DateTime(2026, 12, 18)), 'Jum');
      expect(dayName(DateTime(2026, 12, 20)), 'Min');
    });
  });
  group('Durasi istirahat', () {
    test('setelah sesi fokus ke-3 istirahat 5 menit', () {
      expect(breakMinutes(3), 5);
    });

    test('setelah sesi fokus ke-4 istirahat 15 menit', () {
      expect(breakMinutes(4), 15);
    });
  });

  group('Total menit fokus', () {
    test('6 sesi fokus selesai = 150 menit', () {
      final sessions = sesiPadaHari(DateTime(2026, 12, 18), 6);
      expect(totalMinutes(sessions), 150);
    });

    test('sesi dihentikan pada menit ke-20 tidak dihitung', () {
      final sessions = sesiPadaHari(DateTime(2026, 12, 18), 5);

      // Sesi ke-6 dihentikan di menit 20 -> tidak ditambahkan
      if (isFocusCompleted(const Duration(minutes: 20))) {
        sessions.add(sesi(DateTime(2026, 12, 18, 12)));
      }

      expect(isFocusCompleted(const Duration(minutes: 20)), isFalse);
      expect(totalMinutes(sessions), 125);
    });

    test('sesi yang berjalan penuh 25 menit dihitung', () {
      expect(isFocusCompleted(const Duration(minutes: 25)), isTrue);
    });
  });

  group('Streak', () {
    // 100 menit = 4 sesi, 75 menit = 3 sesi
    final tigaHariTercapai = [
      ...sesiPadaHari(DateTime(2026, 12, 14), 4),
      ...sesiPadaHari(DateTime(2026, 12, 15), 4),
      ...sesiPadaHari(DateTime(2026, 12, 16), 4),
    ];

    test('target 100 tercapai 3 hari berturut-turut = streak 3', () {
      final totals = dailyTotals(tigaHariTercapai);
      expect(calcStreak(totals, 100, DateTime(2026, 12, 16)), 3);
    });

    test('hari berikutnya hanya 75 menit = streak 0', () {
      final totals = dailyTotals([
        ...tigaHariTercapai,
        ...sesiPadaHari(DateTime(2026, 12, 17), 3),
      ]);
      // Dihitung keesokan harinya, setelah tanggal 17 berakhir
      expect(calcStreak(totals, 100, DateTime(2026, 12, 18)), 0);
    });
  });

  group('Statistik harian dan mingguan', () {
    test('total hari ini dan minggu ini', () {
      final today = DateTime(2026, 12, 18);
      final totals = dailyTotals([
        ...sesiPadaHari(today, 2), // 50 menit hari ini
        ...sesiPadaHari(DateTime(2026, 12, 15), 2), // Senin minggu ini, dihitun
        ...sesiPadaHari(
          DateTime(2026, 12, 10),
          2,
        ), // Kamis minggu lalu, tidak dihitung
      ]);
      expect(todayMinutes(totals, today), 50);
      expect(weekMinutes(totals, today), 100);
    });
  });

  test('statistik mingguan di-reset setiap Senin', () {
    final totals = dailyTotals([
      ...sesiPadaHari(DateTime(2026, 12, 20), 4), // Minggu, minggu lalu
    ]);
    // Senin 21 Des: minggu baru, total kembali 0
    expect(weekMinutes(totals, DateTime(2026, 12, 21)), 0);
    // Minggu 20 Des: masih minggu yang sama, terhitung 100
    expect(weekMinutes(totals, DateTime(2026, 12, 20)), 100);
  });

  group('Validasi', () {
    test('nama mata kuliah', () {
      expect(validateCourseName('', []), 'Nama mata kuliah wajib diisi');
      expect(validateCourseName('AB', []), 'Nama minimal 3 karakter');
      expect(
        validateCourseName('basis data', ['Basis Data']),
        'Mata kuliah ini sudah ada',
      );
      expect(
        validateCourseName('Basis Data', [
          'Basis Data',
        ], currentName: 'Basis Data'),
        isNull,
      );
      expect(validateCourseName('Algoritma', []), isNull);
    });

    test('SKS opsional', () {
      expect(validateSks(''), isNull);
      expect(validateSks('abc'), 'SKS harus berupa angka');
      expect(validateSks('0'), 'SKS harus antara 1 dan 30');
      expect(validateSks('31'), 'SKS harus antara 1 dan 30');
      expect(validateSks('3'), isNull);
    });

    test('target harian', () {
      expect(validateDailyTarget(''), 'Target wajib diisi');
      expect(validateDailyTarget('abc'), 'Target harus berupa angka');
      expect(validateDailyTarget('10'), 'Target harus antara 25 dan 720 menit');
      expect(validateDailyTarget('100'), isNull);
    });
  });

  group('Model', () {
    test('Course toMap lalu fromMap menghasilkan data yang sama', () {
      const course = Course(id: 1, name: 'Basis Data', sks: null);
      final hasil = Course.fromMap(course.toMap());
      expect(hasil.id, 1);
      expect(hasil.name, 'Basis Data');
      expect(hasil.sks, isNull);
    });

    test('Session toMap lalu fromMap menghasilkan data yang sama', () {
      final session = Session(
        id: 5,
        courseId: 2,
        durationMinutes: 25,
        completedAt: DateTime(2026, 12, 18, 9, 30),
      );
      final hasil = Session.fromMap(session.toMap());
      expect(hasil.courseId, 2);
      expect(hasil.durationMinutes, 25);
      expect(hasil.completedAt, DateTime(2026, 12, 18, 9, 30));
    });
  });
}

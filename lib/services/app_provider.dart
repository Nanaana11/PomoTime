import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../db/database_helper.dart';
import '../models/course.dart';
import '../models/session.dart';
import 'pomodoro_service.dart';

class AppProvider extends ChangeNotifier {
  final _db = DatabaseHelper.instance;

  List<Course> courses = [];
  List<Session> sessions = [];
  int dailyTarget = defaultDailyTarget;
  bool isLoading = false;
  String? errorMessage;

  /// Memuat semua data dari database dan shared_preferences.
  Future<void> load() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      courses = await _db.getCourses();
      sessions = await _db.getSessions();
      final prefs = await SharedPreferences.getInstance();
      dailyTarget = prefs.getInt('daily_target') ?? defaultDailyTarget;
    } catch (e) {
      errorMessage = 'Gagal memuat data.\n$e';
    }

    isLoading = false;
    notifyListeners();
  }

  // ===== COURSE =====

  Future<void> addCourse(Course course) async {
    await _db.insertCourse(course);
    courses = await _db.getCourses();
    notifyListeners();
  }

  Future<void> updateCourse(Course course) async {
    await _db.updateCourse(course);
    courses = await _db.getCourses();
    notifyListeners();
  }

  Future<void> deleteCourse(int id) async {
    await _db.deleteCourse(id);
    courses = await _db.getCourses();
    sessions = await _db.getSessions();
    notifyListeners();
  }

  List<String> get courseNames => courses.map((c) => c.name).toList();

  String courseName(int id) {
    for (final course in courses) {
      if (course.id == id) return course.name;
    }
    return '-';
  }

  // ===== SESSION & TARGET =====

  Future<void> addSession(Session session) async {
    await _db.insertSession(session);
    sessions = await _db.getSessions();
    notifyListeners();
  }

  Future<void> setDailyTarget(int target) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('daily_target', target);
    dailyTarget = target;
    notifyListeners();
  }

  List<Session> sessionsForCourse(int courseId) {
    return sessions.where((s) => s.courseId == courseId).toList();
  }

  // ===== STATISTIK (memakai aturan dari pomodoro_service) =====

  Map<DateTime, int> get _totals => dailyTotals(sessions);

  int get todayTotal => todayMinutes(_totals, DateTime.now());
  int get weekTotal => weekMinutes(_totals, DateTime.now());
  int get streak => calcStreak(_totals, dailyTarget, DateTime.now());

  /// Total menit mingguan
  List<MapEntry<DateTime, int>> get thisWeek {
    final totals = _totals;
    final monday = startOfWeek(DateTime.now());
    return List.generate(7, (i) {
      final day = DateTime(monday.year, monday.month, monday.day + i);
      return MapEntry(day, totals[day] ?? 0);
    });
  }
}

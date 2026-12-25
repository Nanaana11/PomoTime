import 'package:sqflite/sqflite.dart';

import '../models/course.dart';
import '../models/session.dart';

class DatabaseHelper {
  // Singleton: hanya ada satu objek DatabaseHelper di seluruh aplikasi
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  Database? _database;

  Future<Database> get database async {
    _database ??= await _open();
    return _database!;
  }

  Future<Database> _open() async {
    final path = '${await getDatabasesPath()}/pomodoro.db';
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE courses (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            sks INTEGER
          )
        ''');
        await db.execute('''
          CREATE TABLE sessions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            course_id INTEGER NOT NULL,
            duration_minutes INTEGER NOT NULL,
            completed_at TEXT NOT NULL
          )
        ''');
      },
    );
  }

  // ===== COURSE (CRUD) =====

  Future<List<Course>> getCourses() async {
    final db = await database;
    final rows = await db.query('courses', orderBy: 'name ASC');
    return rows.map((row) => Course.fromMap(row)).toList();
  }

  Future<int> insertCourse(Course course) async {
    final db = await database;
    final data = course.toMap()..remove('id');
    return db.insert('courses', data);
  }

  Future<void> updateCourse(Course course) async {
    final db = await database;
    await db.update(
      'courses',
      course.toMap(),
      where: 'id = ?',
      whereArgs: [course.id],
    );
  }

  /// Menghapus mata kuliah beserta semua sesinya.
  Future<void> deleteCourse(int id) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('sessions', where: 'course_id = ?', whereArgs: [id]);
      await txn.delete('courses', where: 'id = ?', whereArgs: [id]);
    });
  }

  // ===== SESSION =====

  Future<List<Session>> getSessions() async {
    final db = await database;
    final rows = await db.query('sessions', orderBy: 'completed_at DESC');
    return rows.map((row) => Session.fromMap(row)).toList();
  }

  Future<int> insertSession(Session session) async {
    final db = await database;
    final data = session.toMap()..remove('id');
    return db.insert('sessions', data);
  }
}

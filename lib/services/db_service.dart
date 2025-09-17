import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBService {
  static Database? _db;

  static Future<Database> init() async {
    if (_db != null) return _db!;
    String path = join(await getDatabasesPath(), 'study_helper.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE lectures(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            time TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE assignments(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            date TEXT
          )
        ''');
      },
    );
    return _db!;
  }

  static Future<int> insertLecture(Map<String, dynamic> lecture) async {
    final db = await init();
    return await db.insert('lectures', lecture);
  }

  static Future<List<Map<String, dynamic>>> getLectures() async {
    final db = await init();
    return await db.query('lectures');
  }

  static Future<int> insertAssignment(Map<String, dynamic> assignment) async {
    final db = await init();
    return await db.insert('assignments', assignment);
  }

  static Future<List<Map<String, dynamic>>> getAssignments() async {
    final db = await init();
    return await db.query('assignments');
  }
}

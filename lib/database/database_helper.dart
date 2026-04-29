import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'reports.db');
    
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDatabase,
      onOpen: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE reports(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        patientName TEXT NOT NULL,
        testName TEXT NOT NULL,
        date TEXT NOT NULL,
        status TEXT NOT NULL,
        reportId TEXT NOT NULL,
        doctor TEXT NOT NULL,
        filePath TEXT,
        fileName TEXT
      )
    ''');
  }

  Future<int> insertReport(Map<String, dynamic> report) async {
    final db = await database;
    return await db.insert('reports', report);
  }

  Future<List<Map<String, dynamic>>> getAllReports() async {
    final db = await database;
    return await db.query('reports', orderBy: 'id DESC');
  }

  Future<int> updateReport(int id, Map<String, dynamic> report) async {
    final db = await database;
    return await db.update('reports', report, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteReport(int id) async {
    final db = await database;
    return await db.delete('reports', where: 'id = ?', whereArgs: [id]);
  }
}
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database?> get database async {
    if (kIsWeb) return null; // Web doesn't use SQLite
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'medical_records.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE medical_records(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        patientName TEXT NOT NULL,
        testName TEXT NOT NULL,
        fileName TEXT NOT NULL,
        filePath TEXT NOT NULL,
        date TEXT NOT NULL,
        status TEXT NOT NULL
      )
    ''');
  }

  Future<int> insertRecord(Map<String, dynamic> record) async {
    try {
      if (kIsWeb) {
        return await _insertRecordWeb(record);
      }
      final db = await database;
      final result = await db!.insert('medical_records', record);
      print('Record inserted with ID: $result');
      return result;
    } catch (e) {
      print('Error inserting record: $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getAllRecords() async {
    try {
      if (kIsWeb) {
        return await _getAllRecordsWeb();
      }
      final db = await database;
      final result = await db!.query('medical_records', orderBy: 'id DESC');
      print('Retrieved ${result.length} records');
      return result;
    } catch (e) {
      print('Error getting records: $e');
      return [];
    }
  }

  Future<int> deleteRecord(int id) async {
    if (kIsWeb) {
      return await _deleteRecordWeb(id);
    }
    final db = await database;
    return await db!.delete('medical_records', where: 'id = ?', whereArgs: [id]);
  }

  // Web storage methods using SharedPreferences
  Future<int> _insertRecordWeb(Map<String, dynamic> record) async {
    final prefs = await SharedPreferences.getInstance();
    final records = await _getAllRecordsWeb();
    int newId = 1;
    if (records.isNotEmpty) {
      final ids = records.map((r) => (r['id'] as num).toInt()).toList();
      newId = ids.reduce((a, b) => a > b ? a : b) + 1;
    }
    record['id'] = newId;
    records.add(record);
    await prefs.setString('medical_records', jsonEncode(records));
    return newId;
  }

  Future<List<Map<String, dynamic>>> _getAllRecordsWeb() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final recordsJson = prefs.getString('medical_records');
      if (recordsJson == null || recordsJson.isEmpty) return [];
      final List<dynamic> recordsList = jsonDecode(recordsJson);
      return recordsList.map((e) => Map<String, dynamic>.from(e)).toList();
    } catch (e) {
      print('Error getting web records: $e');
      return [];
    }
  }

  Future<int> _deleteRecordWeb(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final records = await _getAllRecordsWeb();
    records.removeWhere((record) => (record['id'] as num).toInt() == id);
    await prefs.setString('medical_records', jsonEncode(records));
    return 1;
  }
}
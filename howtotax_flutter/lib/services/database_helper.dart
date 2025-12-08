import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/calculation_history.dart';

/// Database helper for local storage (Offline mode)
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('thai_tax_easy.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE calculation_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tax_year INTEGER NOT NULL,
        saved_at TEXT NOT NULL,
        label TEXT,
        salary REAL NOT NULL,
        freelance REAL NOT NULL,
        merchant REAL NOT NULL,
        total_income REAL NOT NULL,
        total_expense REAL NOT NULL,
        total_allowance REAL NOT NULL,
        net_income REAL NOT NULL,
        tax_amount REAL NOT NULL,
        effective_rate REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  // =============== Calculation History ===============

  Future<int> insertHistory(CalculationHistory history) async {
    final db = await database;
    return await db.insert('calculation_history', history.toMap());
  }

  Future<List<CalculationHistory>> getAllHistory() async {
    final db = await database;
    final result = await db.query(
      'calculation_history',
      orderBy: 'saved_at DESC',
    );
    return result.map((map) => CalculationHistory.fromMap(map)).toList();
  }

  Future<List<CalculationHistory>> getHistoryByYear(int year) async {
    final db = await database;
    final result = await db.query(
      'calculation_history',
      where: 'tax_year = ?',
      whereArgs: [year],
      orderBy: 'saved_at DESC',
    );
    return result.map((map) => CalculationHistory.fromMap(map)).toList();
  }

  Future<CalculationHistory?> getLatestHistory() async {
    final db = await database;
    final result = await db.query(
      'calculation_history',
      orderBy: 'saved_at DESC',
      limit: 1,
    );
    if (result.isEmpty) return null;
    return CalculationHistory.fromMap(result.first);
  }

  Future<int> updateHistory(CalculationHistory history) async {
    final db = await database;
    return await db.update(
      'calculation_history',
      history.toMap(),
      where: 'id = ?',
      whereArgs: [history.id],
    );
  }

  Future<int> deleteHistory(int id) async {
    final db = await database;
    return await db.delete(
      'calculation_history',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteAllHistory() async {
    final db = await database;
    return await db.delete('calculation_history');
  }

  // =============== Settings ===============

  Future<void> setSetting(String key, String value) async {
    final db = await database;
    await db.insert(
      'settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> getSetting(String key) async {
    final db = await database;
    final result = await db.query(
      'settings',
      where: 'key = ?',
      whereArgs: [key],
    );
    if (result.isEmpty) return null;
    return result.first['value'] as String;
  }

  // =============== Statistics ===============

  Future<Map<int, double>> getTaxByYear() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT tax_year, MAX(tax_amount) as max_tax
      FROM calculation_history
      GROUP BY tax_year
      ORDER BY tax_year DESC
    ''');
    
    return {
      for (var row in result)
        row['tax_year'] as int: row['max_tax'] as double,
    };
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}

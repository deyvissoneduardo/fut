import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._({String? dbPath}) : _dbPath = dbPath;

  static AppDatabase? _instance;
  static Database? _database;

  final String? _dbPath;

  static const int _version = 1;

  static Future<AppDatabase> getInstance({String? dbPath}) async {
    if (_instance == null) {
      _instance = AppDatabase._(dbPath: dbPath);
      await _instance!._init();
    }
    return _instance!;
  }

  static void resetForTesting() {
    _instance = null;
    _database = null;
  }

  Future<void> _init() async {
    _database ??= await _openDatabase();
  }

  Future<Database> _openDatabase() async {
    final path = _dbPath ?? await _defaultPath();
    return openDatabase(path, version: _version, onCreate: _onCreate);
  }

  Future<String> _defaultPath() async {
    final dir = await getApplicationDocumentsDirectory();
    return p.join(dir.path, 'appfut.db');
  }

  Future<Database> get database async {
    await _init();
    return _database!;
  }

  Future<void> clearAll() async {
    final db = await database;
    await db.delete('nomes');
    await db.delete('divided_lists');
    await db.delete('historico');
    await db.delete('config');
  }

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE nomes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT NOT NULL,
        ordem INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE divided_lists (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        data TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE historico (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        data TEXT NOT NULL,
        ordem INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE config (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }
}

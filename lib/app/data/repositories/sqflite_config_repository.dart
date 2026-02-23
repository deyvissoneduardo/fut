import 'package:sqflite/sqflite.dart';

import '../../domain/repositories/config_repository.dart';
import '../database/app_database.dart';

class SqfliteConfigRepository implements ConfigRepository {
  SqfliteConfigRepository(this._db);

  final AppDatabase _db;

  static const String _key = 'jogadores_por_time';

  @override
  Future<String?> loadJogadoresPorTime() async {
    final db = await _db.database;
    final rows = await db.query('config', where: 'key = ?', whereArgs: [_key]);
    if (rows.isEmpty) return null;
    return rows.first['value'] as String?;
  }

  @override
  Future<void> saveJogadoresPorTime(String value) async {
    final db = await _db.database;
    await db.insert('config', {
      'key': _key,
      'value': value,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}

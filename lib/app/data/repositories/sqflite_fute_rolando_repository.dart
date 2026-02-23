import 'package:sqflite/sqflite.dart';

import '../../domain/repositories/fute_rolando_repository.dart';
import '../database/app_database.dart';

class SqfliteFuteRolandoRepository implements FuteRolandoRepository {
  SqfliteFuteRolandoRepository(this._db);

  final AppDatabase _db;

  static const String _key = 'fute_rolando';

  @override
  Future<bool> load() async {
    final db = await _db.database;
    final rows = await db.query('config', where: 'key = ?', whereArgs: [_key]);
    if (rows.isEmpty) return true;
    final value = rows.first['value'] as String?;
    return value == 'true';
  }

  @override
  Future<void> save(bool value) async {
    final db = await _db.database;
    await db.insert('config', {
      'key': _key,
      'value': value.toString(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}

import 'dart:convert';

import '../../domain/repositories/history_repository.dart';
import '../database/app_database.dart';

class SqfliteHistoryRepository implements HistoryRepository {
  SqfliteHistoryRepository(this._db);

  final AppDatabase _db;

  @override
  Future<List<List<List<String>>>> load() async {
    final db = await _db.database;
    final rows = await db.query('historico', orderBy: 'ordem ASC');
    return rows.map((r) {
      final data = r['data'] as String;
      final decoded = json.decode(data) as List<dynamic>;
      return decoded
          .map((list) => List<String>.from(list as List<dynamic>))
          .toList();
    }).toList();
  }

  @override
  Future<void> save(List<List<List<String>>> history) async {
    final db = await _db.database;
    await db.delete('historico');
    for (var i = 0; i < history.length; i++) {
      await db.insert('historico', {
        'data': json.encode(history[i]),
        'ordem': i,
      });
    }
  }
}

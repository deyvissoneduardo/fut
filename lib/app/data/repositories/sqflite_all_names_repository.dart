import '../../domain/repositories/all_names_repository.dart';
import '../database/app_database.dart';

class SqfliteAllNamesRepository implements AllNamesRepository {
  SqfliteAllNamesRepository(this._db);

  final AppDatabase _db;

  @override
  Future<List<String>> load() async {
    final db = await _db.database;
    final rows = await db.query('nomes', orderBy: 'ordem ASC');
    return rows.map((r) => r['nome'] as String).toList();
  }

  @override
  Future<void> save(List<String> names) async {
    final db = await _db.database;
    await db.delete('nomes');
    for (var i = 0; i < names.length; i++) {
      await db.insert('nomes', {'nome': names[i], 'ordem': i});
    }
  }
}

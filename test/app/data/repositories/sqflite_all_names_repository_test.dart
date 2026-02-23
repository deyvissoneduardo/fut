import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:appfut/app/data/database/app_database.dart';
import 'package:appfut/app/data/repositories/sqflite_all_names_repository.dart';

void main() {
  late SqfliteAllNamesRepository repository;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    AppDatabase.resetForTesting();
    final db = await AppDatabase.getInstance(dbPath: inMemoryDatabasePath);
    repository = SqfliteAllNamesRepository(db);
  });

  group('SqfliteAllNamesRepository', () {
    test('load retorna nomes padrão quando não há dados', () async {
      final result = await repository.load();
      expect(result.length, 19);
      expect(result.first, '01');
      expect(result.last, '19');
    });

    test('save e load persistem nomes corretamente', () async {
      final names = ['Alice', 'Bob', 'Carol'];
      await repository.save(names);
      final loaded = await repository.load();
      expect(loaded, names);
    });
  });
}

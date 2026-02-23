import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:appfut/app/data/database/app_database.dart';
import 'package:appfut/app/data/repositories/sqflite_history_repository.dart';

void main() {
  late SqfliteHistoryRepository repository;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    AppDatabase.resetForTesting();
    final db = await AppDatabase.getInstance(dbPath: inMemoryDatabasePath);
    repository = SqfliteHistoryRepository(db);
  });

  group('SqfliteHistoryRepository', () {
    test('load retorna lista vazia quando não há dados', () async {
      final result = await repository.load();
      expect(result, isEmpty);
    });

    test('save e load persistem histórico corretamente', () async {
      final history = <List<List<String>>>[
        [
          ['A', 'B'],
          ['C'],
        ],
        [
          ['X'],
          ['Y', 'Z'],
        ],
      ];
      await repository.save(history);
      final loaded = await repository.load();
      expect(loaded, history);
    });
  });
}

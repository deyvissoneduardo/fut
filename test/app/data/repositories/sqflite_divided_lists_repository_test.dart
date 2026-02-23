import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:appfut/app/data/database/app_database.dart';
import 'package:appfut/app/data/repositories/sqflite_divided_lists_repository.dart';

void main() {
  late SqfliteDividedListsRepository repository;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    AppDatabase.resetForTesting();
    final db = await AppDatabase.getInstance(dbPath: inMemoryDatabasePath);
    repository = SqfliteDividedListsRepository(db);
  });

  group('SqfliteDividedListsRepository', () {
    test('load retorna lista vazia quando não há dados', () async {
      final result = await repository.load();
      expect(result, isEmpty);
    });

    test('save e load persistem listas corretamente', () async {
      final lists = <List<String>>[
        ['Alice', 'Bob', 'Carol'],
        ['Dave', 'Eve'],
      ];
      await repository.save(lists);
      final loaded = await repository.load();
      expect(loaded, lists);
    });

    test('save sobrescreve dados anteriores', () async {
      await repository.save([
        ['A', 'B'],
      ]);
      final novo = <List<String>>[
        ['X'],
        ['Y', 'Z'],
      ];
      await repository.save(novo);
      final loaded = await repository.load();
      expect(loaded, novo);
    });
  });
}

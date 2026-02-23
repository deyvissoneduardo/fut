import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:appfut/app/data/database/app_database.dart';
import 'package:appfut/app/data/repositories/sqflite_fute_rolando_repository.dart';

void main() {
  late SqfliteFuteRolandoRepository repository;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    AppDatabase.resetForTesting();
    final db = await AppDatabase.getInstance(dbPath: inMemoryDatabasePath);
    repository = SqfliteFuteRolandoRepository(db);
  });

  group('SqfliteFuteRolandoRepository', () {
    test('load retorna true quando não há dados', () async {
      final result = await repository.load();
      expect(result, true);
    });

    test('save e load persistem valor corretamente', () async {
      await repository.save(false);
      expect(await repository.load(), false);
      await repository.save(true);
      expect(await repository.load(), true);
    });
  });
}

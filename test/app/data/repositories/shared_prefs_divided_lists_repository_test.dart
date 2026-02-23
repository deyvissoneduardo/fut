import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:appfut/app/data/repositories/shared_prefs_divided_lists_repository.dart';

void main() {
  late SharedPrefsDividedListsRepository repository;

  setUpAll(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  setUp(() async {
    final prefs = await SharedPreferences.getInstance();
    repository = SharedPrefsDividedListsRepository(prefs);
  });

  group('SharedPrefsDividedListsRepository', () {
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

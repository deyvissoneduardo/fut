import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../../domain/repositories/divided_lists_repository.dart';
import '../database/app_database.dart';

class SqfliteDividedListsRepository implements DividedListsRepository {
  SqfliteDividedListsRepository(this._db);

  final AppDatabase _db;

  @override
  Future<List<List<String>>> load() async {
    final db = await _db.database;
    final rows = await db.query('divided_lists');
    if (rows.isEmpty) return [];
    final data = rows.first['data'] as String?;
    if (data == null || data.isEmpty) return [];
    final decoded = json.decode(data) as List<dynamic>;
    return decoded
        .map((list) => List<String>.from(list as List<dynamic>))
        .toList();
  }

  @override
  Future<void> save(List<List<String>> lists) async {
    final db = await _db.database;
    final data = json.encode(lists);
    await db.insert('divided_lists', {
      'id': 1,
      'data': data,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}

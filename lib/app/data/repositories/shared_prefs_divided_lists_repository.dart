import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/repositories/divided_lists_repository.dart';

class SharedPrefsDividedListsRepository implements DividedListsRepository {
  SharedPrefsDividedListsRepository(this._prefs);

  final SharedPreferences _prefs;

  static const String _key = 'dividedLists';

  @override
  Future<List<List<String>>> load() async {
    final saved = _prefs.getString(_key);
    if (saved == null) return [];

    final List<dynamic> decoded = json.decode(saved) as List<dynamic>;
    return decoded
        .map((list) => List<String>.from(list as List<dynamic>))
        .toList();
  }

  @override
  Future<void> save(List<List<String>> lists) async {
    await _prefs.setString(_key, json.encode(lists));
  }
}

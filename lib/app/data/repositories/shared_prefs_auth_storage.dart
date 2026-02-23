import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/repositories/auth_storage.dart';

class SharedPrefsAuthStorage implements AuthStorage {
  SharedPrefsAuthStorage(this._prefs);

  final SharedPreferences _prefs;

  static const String _keyToken = 'auth_token';
  static const String _keyUserId = 'auth_user_id';

  @override
  Future<void> saveToken(String token) async {
    await _prefs.setString(_keyToken, token);
  }

  @override
  Future<String?> getToken() async => _prefs.getString(_keyToken);

  @override
  Future<void> saveUserId(String userId) async {
    await _prefs.setString(_keyUserId, userId);
  }

  @override
  Future<String?> getUserId() async => _prefs.getString(_keyUserId);

  @override
  Future<void> clear() async {
    await _prefs.remove(_keyToken);
    await _prefs.remove(_keyUserId);
  }

  @override
  Future<bool> hasToken() async =>
      _prefs.getString(_keyToken)?.isNotEmpty ?? false;
}

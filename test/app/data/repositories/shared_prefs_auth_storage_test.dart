import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:appfut/app/data/repositories/shared_prefs_auth_storage.dart';

void main() {
  late SharedPrefsAuthStorage storage;

  setUpAll(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  setUp(() async {
    final prefs = await SharedPreferences.getInstance();
    storage = SharedPrefsAuthStorage(prefs);
  });

  group('SharedPrefsAuthStorage', () {
    test('hasToken retorna false quando vazio', () async {
      expect(await storage.hasToken(), isFalse);
    });

    test('saveToken e getToken persistem token', () async {
      await storage.saveToken('token123');
      expect(await storage.getToken(), 'token123');
      expect(await storage.hasToken(), isTrue);
    });

    test('saveUserId e getUserId persistem userId', () async {
      await storage.saveUserId('uuid-456');
      expect(await storage.getUserId(), 'uuid-456');
    });

    test('clear remove token e userId', () async {
      await storage.saveToken('t');
      await storage.saveUserId('u');
      await storage.clear();
      expect(await storage.getToken(), isNull);
      expect(await storage.getUserId(), isNull);
      expect(await storage.hasToken(), isFalse);
    });
  });
}

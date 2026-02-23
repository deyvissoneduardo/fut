import 'package:flutter/material.dart';

import '../../domain/repositories/fute_rolando_repository.dart';

class FuteRolandoNotifier extends ChangeNotifier {
  FuteRolandoNotifier(this._repository);

  final FuteRolandoRepository _repository;

  bool _futeRolando = true;
  bool get futeRolando => _futeRolando;

  Future<void> load() async {
    _futeRolando = await _repository.load();
    notifyListeners();
  }

  Future<void> setFuteRolando(bool value) async {
    if (_futeRolando == value) return;
    _futeRolando = value;
    await _repository.save(value);
    notifyListeners();
  }
}

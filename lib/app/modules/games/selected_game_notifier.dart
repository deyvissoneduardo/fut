import 'package:flutter/material.dart';

/// Mantém o jogo selecionado para navegação após a GamesScreen.
/// Quando null, exibe GamesScreen; quando preenchido, exibe HomePage/ListTimePage.
class SelectedGameNotifier extends ChangeNotifier {
  String? _selectedGameId;
  String? get selectedGameId => _selectedGameId;

  void selectGame(String gameId) {
    _selectedGameId = gameId;
    notifyListeners();
  }

  void clearSelection() {
    _selectedGameId = null;
    notifyListeners();
  }
}

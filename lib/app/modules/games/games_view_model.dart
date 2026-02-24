import 'package:flutter/material.dart';

import '../../core/exceptions/repository_exception.dart';
import '../../core/types/either.dart';
import '../../domain/models/game/create_game_request.dart';
import '../../domain/models/game/game_model.dart';
import '../../domain/repositories/game_repository.dart';
import 'games_state.dart';

class GamesViewModel extends ChangeNotifier {
  GamesViewModel(this._gameRepo);

  final GameRepository _gameRepo;

  GamesState _state = GamesState.initial;
  GamesState get state => _state;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool get isLoading => _state == GamesState.loading;

  List<GameModel> _games = [];

  /// Apenas jogos da data atual em diante (inclusive hoje).
  List<GameModel> get visibleGames {
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    return _games
        .where((g) {
          final gameDate = DateTime(
            g.gameDate.year,
            g.gameDate.month,
            g.gameDate.day,
          );
          return !gameDate.isBefore(todayDate);
        })
        .toList()
      ..sort((a, b) => a.gameDate.compareTo(b.gameDate));
  }

  Future<void> loadGames() async {
    _state = GamesState.loading;
    _errorMessage = null;
    notifyListeners();

    final result = await _gameRepo.getGames();
    switch (result) {
      case Success(value: final games):
        _games = games;
        _state = GamesState.success;
      case Failure(exception: final e):
        _errorMessage = e.message;
        _state = GamesState.error;
    }
    notifyListeners();
  }

  Future<Either<RepositoryException, GameModel>> createGame(
    CreateGameRequest request,
  ) async {
    return _gameRepo.createGame(request);
  }

  Future<Either<RepositoryException, GameModel>> releaseGame(String id) async {
    return _gameRepo.releaseGame(id);
  }

  void clearError() {
    if (_state == GamesState.error) {
      _state = GamesState.initial;
      _errorMessage = null;
      notifyListeners();
    }
  }
}

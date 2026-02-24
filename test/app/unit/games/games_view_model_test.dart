import 'package:flutter_test/flutter_test.dart';

import 'package:appfut/app/core/exceptions/repository_exception.dart';
import 'package:appfut/app/core/types/either.dart';
import 'package:appfut/app/domain/models/game/create_game_request.dart';
import 'package:appfut/app/domain/models/game/game_model.dart';
import 'package:appfut/app/modules/games/games_state.dart';
import 'package:appfut/app/modules/games/games_view_model.dart';

import '../../helpers/fake_game_repository.dart';

final _mockGame = GameModel(
  id: '58aAE5Ff-66a7-e5FE-527F-7E2dEF13EA52',
  gameDate: DateTime(2026, 3, 10, 21, 30),
  released: false,
  createdAt: DateTime(2026, 3, 1),
  updatedAt: DateTime(2026, 3, 1),
);

void main() {
  group('GamesViewModel', () {
    late FakeGameRepository fakeRepo;
    late GamesViewModel viewModel;

    setUp(() {
      fakeRepo = FakeGameRepository();
      viewModel = GamesViewModel(fakeRepo);
    });

    test('loadGames sucesso retorna lista e estado success', () async {
      fakeRepo.getGamesResult = Success([_mockGame]);

      await viewModel.loadGames();

      expect(viewModel.state, GamesState.success);
      expect(viewModel.visibleGames, isNotEmpty);
      expect(viewModel.visibleGames.first.id, _mockGame.id);
    });

    test('loadGames erro retorna estado error e errorMessage', () async {
      fakeRepo.getGamesResult =
          Failure(RepositoryException('Erro ao listar jogos'));

      await viewModel.loadGames();

      expect(viewModel.state, GamesState.error);
      expect(viewModel.errorMessage, isNotNull);
      expect(viewModel.errorMessage, contains('Erro'));
    });

    test('loadGames lista vazia retorna success com visibleGames vazio',
        () async {
      fakeRepo.getGamesResult = Success(<GameModel>[]);

      await viewModel.loadGames();

      expect(viewModel.state, GamesState.success);
      expect(viewModel.visibleGames, isEmpty);
    });

    test('loadGames filtra jogos anteriores a hoje', () async {
      final hoje = DateTime.now();
      final ontem = hoje.subtract(const Duration(days: 1));
      final amanha = hoje.add(const Duration(days: 1));
      final gamePassado = GameModel(
        id: '1',
        gameDate: DateTime(ontem.year, ontem.month, ontem.day, 10, 0),
        released: false,
        createdAt: ontem,
        updatedAt: ontem,
      );
      final gameFuturo = GameModel(
        id: '2',
        gameDate: DateTime(amanha.year, amanha.month, amanha.day, 10, 0),
        released: false,
        createdAt: hoje,
        updatedAt: hoje,
      );
      fakeRepo.getGamesResult = Success([gamePassado, gameFuturo]);

      await viewModel.loadGames();

      expect(viewModel.state, GamesState.success);
      expect(viewModel.visibleGames.length, 1);
      expect(viewModel.visibleGames.first.id, '2');
    });

    test('createGame sucesso retorna Success', () async {
      fakeRepo.createGameResult = Success(_mockGame);

      final result = await viewModel.createGame(
        CreateGameRequest(startDate: '2026-03-10', startHour: '21:30'),
      );

      expect(result.isSuccess, isTrue);
    });

    test('createGame erro retorna Failure', () async {
      fakeRepo.createGameResult =
          Failure(RepositoryException('Falha ao criar'));

      final result = await viewModel.createGame(
        CreateGameRequest(startDate: '2026-03-10', startHour: '21:30'),
      );

      expect(result.isFailure, isTrue);
    });

    test('releaseGame sucesso retorna Success', () async {
      fakeRepo.releaseGameResult = Success(_mockGame);

      final result = await viewModel.releaseGame(_mockGame.id);

      expect(result.isSuccess, isTrue);
    });

    test('releaseGame erro retorna Failure', () async {
      fakeRepo.releaseGameResult =
          Failure(RepositoryException('Erro ao liberar'));

      final result = await viewModel.releaseGame(_mockGame.id);

      expect(result.isFailure, isTrue);
    });

    test('clearError reseta estado error para initial', () async {
      fakeRepo.getGamesResult =
          Failure(RepositoryException('Erro'));
      await viewModel.loadGames();
      expect(viewModel.state, GamesState.error);

      viewModel.clearError();

      expect(viewModel.state, GamesState.initial);
      expect(viewModel.errorMessage, isNull);
    });
  });
}

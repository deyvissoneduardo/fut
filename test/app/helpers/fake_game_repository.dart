import 'package:appfut/app/core/exceptions/repository_exception.dart';
import 'package:appfut/app/core/types/either.dart';
import 'package:appfut/app/domain/models/game/create_game_request.dart';
import 'package:appfut/app/domain/models/game/game_model.dart';
import 'package:appfut/app/domain/repositories/game_repository.dart';

class FakeGameRepository implements GameRepository {
  Either<RepositoryException, List<GameModel>> getGamesResult =
      Success(<GameModel>[]);
  Either<RepositoryException, GameModel> getGameResult =
      Failure(RepositoryException('Não encontrado'));
  Either<RepositoryException, GameModel> createGameResult =
      Failure(RepositoryException('Erro'));
  Either<RepositoryException, GameModel> releaseGameResult =
      Failure(RepositoryException('Erro'));

  /// Delay opcional para simular requisição assíncrona (ex.: testar loading).
  Duration getGamesDelay = Duration.zero;

  @override
  Future<Either<RepositoryException, List<GameModel>>> getGames() async {
    if (getGamesDelay > Duration.zero) {
      await Future<void>.delayed(getGamesDelay);
    }
    return getGamesResult;
  }

  @override
  Future<Either<RepositoryException, GameModel>> getGame(String id) async =>
      getGameResult;

  @override
  Future<Either<RepositoryException, GameModel>> createGame(
    CreateGameRequest request,
  ) async =>
      createGameResult;

  @override
  Future<Either<RepositoryException, GameModel>> releaseGame(String id) async =>
      releaseGameResult;
}

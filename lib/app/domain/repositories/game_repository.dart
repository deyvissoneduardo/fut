import '../../core/exceptions/repository_exception.dart';
import '../../core/types/either.dart';
import '../models/game/create_game_request.dart';
import '../models/game/game_model.dart';

abstract interface class GameRepository {
  /// GET /api/games — lista ordenada por data
  Future<Either<RepositoryException, List<GameModel>>> getGames();

  /// GET /api/games/{id}
  Future<Either<RepositoryException, GameModel>> getGame(String id);

  /// POST /api/games
  Future<Either<RepositoryException, GameModel>> createGame(
    CreateGameRequest request,
  );

  /// GET /api/games/{id}/release — inicia o jogo
  Future<Either<RepositoryException, GameModel>> releaseGame(String id);
}

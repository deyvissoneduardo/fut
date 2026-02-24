import 'package:dio/dio.dart';

import '../../core/exceptions/repository_exception.dart';
import '../../core/network/dio_rest_client.dart';
import '../../core/types/either.dart';
import '../../domain/models/game/create_game_request.dart';
import '../../domain/models/game/game_model.dart';
import '../../domain/repositories/game_repository.dart';

class GameRepositoryImpl implements GameRepository {
  GameRepositoryImpl({required DioRestClient restClient})
    : _restClient = restClient;

  final DioRestClient _restClient;

  @override
  Future<Either<RepositoryException, List<GameModel>>> getGames() async {
    try {
      final result = await _restClient.client.get('/games');
      final list = (result.data as List)
          .map((e) => GameModel.fromMap(e as Map<String, dynamic>))
          .toList();
      return Success(list);
    } on DioException catch (e) {
      _restClient.logger.error('Falha ao listar jogos');
      if (e.response?.statusCode == 403) {
        _restClient.logger.debug(
          'Resposta 403: ${e.response?.data}',
        );
      }
      final msg = _extractMessage(e, 'Erro ao listar jogos');
      return Failure(RepositoryException(msg));
    }
  }

  @override
  Future<Either<RepositoryException, GameModel>> getGame(String id) async {
    try {
      final result = await _restClient.client.get('/games/$id');
      return Success(GameModel.fromMap(result.data as Map<String, dynamic>));
    } on DioException catch (e) {
      _restClient.logger.error('Falha ao buscar jogo $id');
      final msg = _extractMessage(e, 'Erro ao buscar jogo');
      return Failure(RepositoryException(msg));
    }
  }

  @override
  Future<Either<RepositoryException, GameModel>> createGame(
    CreateGameRequest request,
  ) async {
    try {
      final result = await _restClient.client.post(
        '/games',
        data: request.toMap(),
      );
      return Success(GameModel.fromMap(result.data as Map<String, dynamic>));
    } on DioException catch (e) {
      _restClient.logger.error('Falha ao criar jogo');
      final msg = _extractMessage(e, 'Erro ao criar jogo');
      return Failure(RepositoryException(msg));
    }
  }

  @override
  Future<Either<RepositoryException, GameModel>> releaseGame(String id) async {
    try {
      final result = await _restClient.client.get('/games/$id/release');
      return Success(GameModel.fromMap(result.data as Map<String, dynamic>));
    } on DioException catch (e) {
      _restClient.logger.error('Falha ao liberar jogo $id');
      final msg = _extractMessage(e, 'Erro ao liberar jogo');
      return Failure(RepositoryException(msg));
    }
  }

  String _extractMessage(DioException e, String fallback) {
    final data = e.response?.data;
    if (data is Map && data['message'] != null) {
      return data['message'] as String;
    }
    if (data is String) return data;
    if (e.response?.statusCode == 403) {
      return 'Acesso negado (403). Verifique se sua conta tem permissão.';
    }
    return e.message ?? fallback;
  }
}

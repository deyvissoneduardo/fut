# Prompt — Módulo `games`

## Contexto do projeto

Projeto Flutter em **Clean Architecture** com:
- **Gerenciamento de estado:** `provider` (`ChangeNotifier` + `Consumer`)
- **HTTP:** `dio` via `DioRestClient` centralizado
- **Padrão Either:** implementação própria em `lib/app/core/types/either.dart`
  (`Success<E, S>` / `Failure<E, S>`)
- **Exceção base:** `RepositoryException` em
  `lib/app/core/exceptions/repository_exception.dart`
- **Notificações:** `TopSnackBarService` em
  `lib/app/core/helpers/snackbar_service.dart`
- **Autenticação:** `AuthNotifier` aplica o Bearer token no `DioRestClient`
  via `setAuthToken()` após login bem-sucedido
- **Rotas:** `InitialRoute` decide o destino com base em `AuthNotifier`

---

## 1. Pré-requisito — AuthInterceptor

> **Antes de qualquer coisa**, criar um interceptor dedicado à autenticação
> e registrá-lo no `DioRestClient`.

### 1.1 Novo arquivo: `lib/app/core/network/interceptors/auth_interceptor.dart`

```dart
/// Injeta o Bearer token em cada requisição e loga a presença do header
/// na resposta para facilitar debug.
class AuthInterceptor extends Interceptor {
  final AuthStorage storage;

  AuthInterceptor({required this.storage});

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await storage.getToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    // Loga se o header de autorização estava presente na requisição
    final hasAuth =
        response.requestOptions.headers.containsKey('Authorization');
    // usa AppLogger injetado para registrar — não usar print
    handler.next(response);
  }
}
```

### 1.2 Atualizar `lib/app/core/network/interceptors/logging_interceptor.dart`

Em `onResponse`, adicionar log indicando se o header `Authorization` estava
presente na requisição que gerou a resposta:

```dart
@override
void onResponse(Response response, ResponseInterceptorHandler handler) {
  final hasAuth =
      response.requestOptions.headers.containsKey('Authorization');
  logger.debug(
    '✅ RESPONSE[${response.statusCode}] => PATH: ${response.requestOptions.path}'
    ' | auth: $hasAuth',
  );
  handler.next(response);
}
```

### 1.3 Atualizar `DioRestClient._setupInterceptors()`

Registrar `AuthInterceptor` **antes** do `LoggingInterceptor`:

```dart
void _setupInterceptors() {
  _dio.interceptors.addAll([
    AuthInterceptor(storage: storage), // injetar AuthStorage via construtor
    LoggingInterceptor(logger: logger),
  ]);
}
```

> Adicionar `AuthStorage storage` como parâmetro obrigatório de `DioRestClient`
> e atualizar todos os pontos de criação (injeção de dependências / `main.dart`).

---

## 2. Pacotes necessários

Adicionar ao `pubspec.yaml` (usar `flutter pub add`):

| Pacote | Finalidade |
|---|---|
| `intl` | Formatação de datas (`DateFormat`) |

> Os seletores de data e hora devem usar os widgets nativos do Flutter:
> `showDatePicker` e `showTimePicker` (Material 3 já suportados sem pacote
> adicional). Não adicionar pacotes extras para isso.

---

## 3. Estrutura de arquivos a criar

```
lib/app/
├── domain/
│   ├── models/
│   │   └── game/
│   │       ├── game_model.dart          # entidade Game
│   │       └── create_game_request.dart # body do POST
│   └── repositories/
│       └── game_repository.dart         # interface abstrata
├── data/
│   └── repositories/
│       └── game_repository_impl.dart    # implementação com Dio
└── modules/
    └── games/
        ├── games_view_model.dart        # ChangeNotifier
        ├── games_state.dart             # enum de estados
        ├── games_screen.dart            # tela principal (lista)
        └── widgets/
            ├── game_list_tile.dart      # item da lista
            └── create_game_dialog.dart  # conteúdo do showAdaptiveDialog

test/
├── unit/
│   └── games/
│       └── games_view_model_test.dart
└── widget/
    └── games/
        └── games_screen_test.dart
```

---

## 4. Modelos de domínio

### `lib/app/domain/models/game/game_model.dart`

```dart
import 'dart:convert';

class GameModel {
  final String id;
  final DateTime gameDate;
  final bool released;
  final DateTime createdAt;
  final DateTime updatedAt;

  const GameModel({
    required this.id,
    required this.gameDate,
    required this.released,
    required this.createdAt,
    required this.updatedAt,
  });

  factory GameModel.fromMap(Map<String, dynamic> map) {
    return GameModel(
      id: map['id'] as String,
      gameDate: DateTime.parse(map['gameDate'] as String),
      released: map['released'] as bool,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
    );
  }

  factory GameModel.fromJson(String source) =>
      GameModel.fromMap(json.decode(source) as Map<String, dynamic>);
}
```

### `lib/app/domain/models/game/create_game_request.dart`

```dart
import 'dart:convert';

/// Body enviado ao POST /api/games.
/// startDate: "yyyy-MM-dd"  |  startHour: "HH:mm"
class CreateGameRequest {
  final String startDate;
  final String startHour;

  const CreateGameRequest({
    required this.startDate,
    required this.startHour,
  });

  Map<String, dynamic> toMap() => {
        'startDate': startDate,
        'startHour': startHour,
      };

  String toJson() => json.encode(toMap());
}
```

---

## 5. Repositório

### `lib/app/domain/repositories/game_repository.dart`

```dart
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
```

### `lib/app/data/repositories/game_repository_impl.dart`

Seguir exatamente o mesmo padrão de `auth_repository_impl.dart`:

```dart
import 'package:dio/dio.dart';

import '../../core/exceptions/repository_exception.dart';
import '../../core/network/dio_rest_client.dart';
import '../../core/types/either.dart';
import '../../domain/models/game/create_game_request.dart';
import '../../domain/models/game/game_model.dart';
import '../../domain/repositories/game_repository.dart';

class GameRepositoryImpl implements GameRepository {
  final DioRestClient _restClient;

  GameRepositoryImpl({required DioRestClient restClient})
      : _restClient = restClient;

  @override
  Future<Either<RepositoryException, List<GameModel>>> getGames() async {
    try {
      final result = await _restClient.client.get('/api/games');
      final list = (result.data as List)
          .map((e) => GameModel.fromMap(e as Map<String, dynamic>))
          .toList();
      return Success(list);
    } on DioException catch (e) {
      _restClient.logger.error('Falha ao listar jogos');
      final msg = e.response?.data?['message'] as String? ??
          e.message ??
          'Erro ao listar jogos';
      return Failure(RepositoryException(msg));
    }
  }

  @override
  Future<Either<RepositoryException, GameModel>> getGame(String id) async {
    try {
      final result = await _restClient.client.get('/api/games/$id');
      return Success(GameModel.fromMap(result.data as Map<String, dynamic>));
    } on DioException catch (e) {
      _restClient.logger.error('Falha ao buscar jogo $id');
      final msg = e.response?.data?['message'] as String? ??
          e.message ??
          'Erro ao buscar jogo';
      return Failure(RepositoryException(msg));
    }
  }

  @override
  Future<Either<RepositoryException, GameModel>> createGame(
    CreateGameRequest request,
  ) async {
    try {
      final result = await _restClient.client.post(
        '/api/games',
        data: request.toMap(),
      );
      return Success(GameModel.fromMap(result.data as Map<String, dynamic>));
    } on DioException catch (e) {
      _restClient.logger.error('Falha ao criar jogo');
      final msg = e.response?.data?['message'] as String? ??
          e.message ??
          'Erro ao criar jogo';
      return Failure(RepositoryException(msg));
    }
  }

  @override
  Future<Either<RepositoryException, GameModel>> releaseGame(String id) async {
    try {
      final result =
          await _restClient.client.get('/api/games/$id/release');
      return Success(GameModel.fromMap(result.data as Map<String, dynamic>));
    } on DioException catch (e) {
      _restClient.logger.error('Falha ao liberar jogo $id');
      final msg = e.response?.data?['message'] as String? ??
          e.message ??
          'Erro ao liberar jogo';
      return Failure(RepositoryException(msg));
    }
  }
}
```

---

## 6. ViewModel

### `lib/app/modules/games/games_state.dart`

```dart
enum GamesState { initial, loading, success, error }
```

### `lib/app/modules/games/games_view_model.dart`

Seguir o padrão de `LoginViewModel`:

```dart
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

  Future<Either<RepositoryException, GameModel>> releaseGame(
    String id,
  ) async {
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
```

---

## 7. Tela principal — `games_screen.dart`

### Comportamento esperado

1. `initState` → chama `viewModel.loadGames()`
2. Loading → `CircularProgressIndicator` centralizado
3. Error → exibe mensagem via `TopSnackBarService().showMessageError()`
4. Sucesso com lista vazia → `EmptyState` com ícone de futebol e texto explicativo
5. Sucesso com dados → `ListView` de `GameListTile`
6. FAB (FloatingActionButton) com ícone `add` → abre `showAdaptiveDialog`
   com `CreateGameDialog`
7. Após criar jogo com sucesso → recarrega a lista + mensagem de sucesso
8. Após criar jogo com erro → exibe mensagem de erro

### Regra de acessibilidade da lista

- Exibir **apenas jogos da data atual em diante** (`visibleGames` do ViewModel)
- Jogos anteriores a hoje **não devem aparecer**

---

## 8. Widget `GameListTile`

Informações a exibir por item:

| Campo | Exemplo |
|---|---|
| Data e hora | `"Sáb, 10 de março • 21:30"` (usar `intl/DateFormat`) |
| Status | Chip `"Liberado"` (verde) ou `"Aguardando"` (laranja) com base em `released` |
| Ação | Botão `"Liberar"` (apenas se `!released`) → chama `releaseGame(id)` |

Ao clicar em "Liberar":
- Desabilitar botão durante a requisição
- Sucesso → `TopSnackBarService().showMessageSuccess(context, 'Jogo liberado!')`
  + recarregar lista
- Erro → `TopSnackBarService().showMessageError(context, mensagem)`

---

## 9. Widget `CreateGameDialog`

Usado dentro de `showAdaptiveDialog`. Deve conter:

### Campos

| Campo | Widget | Restrição |
|---|---|---|
| Data (`startDate`) | Botão que abre `showDatePicker` nativo | `firstDate: DateTime.now()` (apenas hoje em diante) |
| Hora (`startHour`) | Botão que abre `showTimePicker` nativo | Sem restrição |

### Formatação para envio

```dart
// startDate → "yyyy-MM-dd"
final startDate = DateFormat('yyyy-MM-dd').format(selectedDate);

// startHour → "HH:mm"
final startHour =
    '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}';
```

### Botões do dialog

- **Cancelar** → fecha o dialog sem ação
- **Criar** (desabilitado até ambos os campos serem preenchidos) → chama
  `viewModel.createGame(request)` e fecha o dialog; o resultado (sucesso/erro)
  é tratado na `GamesScreen`

---

## 10. Navegação — `InitialRoute`

Atualizar `lib/app/modules/home/initial_route.dart` para inserir `GamesScreen`
**entre o login e a `HomePage`/`ListTimePage`**:

```
[Não autenticado] → LoginScreen
[Autenticado]     → GamesScreen → (ao selecionar um jogo) → HomePage/ListTimePage
```

> A `GamesScreen` deve ser a primeira tela após o login bem-sucedido.
> Manter a lógica existente de `FuteRolandoNotifier` para decidir entre
> `HomePage` e `ListTimePage` após o jogo ser selecionado.

---

## 11. Injeção de dependências

Registrar `GameRepository` e `GamesViewModel` no `main.dart` (ou onde as
dependências são injetadas via `MultiProvider`):

```dart
ChangeNotifierProvider(
  create: (context) => GamesViewModel(
    GameRepositoryImpl(restClient: context.read<DioRestClient>()),
  ),
),
```

---

## 12. Testes

### 12.1 Teste unitário — `test/unit/games/games_view_model_test.dart`

Cenários a cobrir:

| Cenário | Mock retorna | Estado esperado |
|---|---|---|
| `loadGames` sucesso | lista de 3 `GameModel` | `GamesState.success`, `visibleGames` sem jogos anteriores a hoje |
| `loadGames` erro | `Failure(RepositoryException('Erro'))` | `GamesState.error`, `errorMessage` não nulo |
| `loadGames` lista vazia | `[]` | `GamesState.success`, `visibleGames` vazio |
| `createGame` sucesso | `Success(GameModel)` | retorna `Success` |
| `createGame` erro | `Failure(RepositoryException('Falha'))` | retorna `Failure` |
| `releaseGame` sucesso | `Success(GameModel)` | retorna `Success` |
| Filtro de datas | lista com passado + futuro | apenas futuros em `visibleGames` |

Usar dados mocados baseados nos exemplos da seção de endpoints:

```dart
final mockGame = GameModel(
  id: '58aAE5Ff-66a7-e5FE-527F-7E2dEF13EA52',
  gameDate: DateTime(2026, 3, 10, 21, 30),
  released: false,
  createdAt: DateTime(2026, 3, 1),
  updatedAt: DateTime(2026, 3, 1),
);
```

### 12.2 Teste de widget — `test/widget/games/games_screen_test.dart`

Cenários a cobrir:

| Cenário | Expectativa |
|---|---|
| Estado de loading | `CircularProgressIndicator` visível |
| Lista com jogos futuros | títulos dos jogos visíveis |
| Lista vazia | mensagem de estado vazio visível |
| Tap no FAB | dialog de criação é exibido |
| Dialog — botão "Criar" desabilitado sem data/hora | botão desabilitado |

---

## 13. Checklist de implementação

- [ ] `AuthInterceptor` criado e registrado no `DioRestClient`
- [ ] `LoggingInterceptor.onResponse` loga presença do header `Authorization`
- [ ] `intl` adicionado ao `pubspec.yaml`
- [ ] `GameModel` e `CreateGameRequest` criados
- [ ] `GameRepository` (interface) e `GameRepositoryImpl` criados
- [ ] Todos os métodos do repositório seguem padrão `Either`
- [ ] `GamesViewModel` com filtro de datas e estados corretos
- [ ] `GamesScreen` com loading, erro, lista e FAB
- [ ] `GameListTile` com chip de status e botão de liberação
- [ ] `CreateGameDialog` com `showDatePicker` (firstDate: hoje) e `showTimePicker`
- [ ] `InitialRoute` atualizado — games antes de home
- [ ] Injeção de dependências configurada
- [ ] Mensagens de sucesso/erro via `TopSnackBarService` em todos os fluxos
- [ ] Testes unitários com dados mocados
- [ ] Testes de widget com mock do ViewModel
- [ ] `dart analyze` sem erros
- [ ] Imports ordenados e sem não utilizados
- [ ] Nenhum `print` em código de produção

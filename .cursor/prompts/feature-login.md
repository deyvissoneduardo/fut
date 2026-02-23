# Implementar feature de login

## Contexto

Elaborar implementação da feature de login seguindo as rules e padrões do projeto. A API retorna em `POST /auth/login`:

```json
{
  "token": "eyJ0eXAiOiJKV1QiLCJhbGciOiJSUzI1NiJ9...",
  "type": "Bearer",
  "expiresIn": 86400,
  "user": {
    "id": "45b99753-00c7-491e-864a-e5b5dad577ad",
    "fullName": "Eduardo",
    "email": "dudu@futebol.com",
    "profile": "ADMIN"
  }
}
```

## Rules aplicáveis

- **dart-coding-standards.mdc:** `dart format`, linhas até 80 chars, PascalCase/camelCase/snake_case, null-safety, `const` onde possível, sem `print`, `log()` para logs.
- **project-structure.mdc:** `lib/app/modules/<feature>/` com `*_page.dart`, `*_view_model.dart`, subpastas `page/`, `widgets/`.
- **flutter-clean-architecture.mdc:** Presentation (UI), Domain (contratos), Data (implementações). Dependências apontando para domain.
- **state-management.mdc:** View Models com `ChangeNotifier`, `context.watch`/`read`, `notifyListeners()`.
- **testing-standards.mdc:** Unit para lógica, widget para UI; mocks/fakes; `test/` espelhando `lib/`.
- **security-and-secrets.mdc:** Não logar tokens ou dados sensíveis; usar variáveis de ambiente para URLs sensíveis se necessário.
- **commits-and-language.mdc:** Commits em pt-BR com tipo semântico.

## Requisitos obrigatórios

### 1. Módulo de auth

- Criar `lib/app/modules/auth/` com:
  - `login_screen.dart` — tela principal de login
  - `login_view_model.dart` — View Model com `ChangeNotifier`
  - `widgets/` — se houver widgets reutilizáveis (ex.: campos de e-mail/senha)

### 2. Tela de login

- Campos: e-mail, senha e botão para acessar
- Validação básica de e-mail e senha não vazia
- Estilo consistente com o tema do app (Material 3, ColorScheme existente em `main.dart`)

### 3. Estados com enum

- Criar enum para estados do login, ex.: `LoginState` com `initial`, `loading`, `success`, `error`
- Usar no `LoginViewModel` e expor à UI

### 4. Tela de acordos / fluxo inicial

- Atualizar `InitialRoute` (ou equivalente) para considerar autenticação:
  - Se **não autenticado** → exibir `LoginScreen` (ou tela de acordos com login)
  - Se **autenticado** → manter fluxo atual (HomePage ou ListTimePage conforme `FuteRolandoNotifier`)
- Atualizar a tela de acordos (ou tela inicial antes do app) com os estados: initial, loading, error, success

### 5. Persistência local

- Salvar **token** localmente (SharedPreferences) para uso em requisições futuras
- Salvar **uuid** (ou `id`) do usuário localmente
- Integrar token no `DioRestClient` via interceptor ou `setAuthToken()` para requisições autenticadas

### 6. Navegação

- Em **sucesso**: navegar para `HomePage` (ou `InitialRoute` com fluxo normal)
- Em **erro**: mostrar mensagem de erro via `TopSnackBarService.showMessageError`

### 7. AuthRepositoryImpl e models

- Analisar `lib/app/data/repositories/auth_repository_impl.dart` e ajustar conforme padrões do projeto
- Garantir que `UserResponse.fromMap` mapeie o campo `id` da API para `uuid` (a API retorna `id`, o modelo usa `uuid`)
- Tratar erros da API de forma adequada (status code, mensagem)

### 8. Testes

- **Widget tests** para `LoginScreen` (ex.: campos visíveis, botão acionável, estados de loading e erro)
- **Unit tests** para `LoginViewModel` (sucesso, falha, estados)
- **Unit tests** para repositório de auth (com Dio mockado) se necessário
- Usar mocks/fakes para `AuthRepository`, `SharedPreferences`, `TopSnackBarService`
- Garantir que `flutter test` passe

## Estrutura sugerida de arquivos

```
lib/app/modules/auth/
├── login_screen.dart
├── login_view_model.dart
└── widgets/           # opcional, se houver

lib/app/data/
├── repositories/
│   └── auth_repository_impl.dart  # revisar
└── repositories/      # ou em core/storage/
    └── auth_storage_repository_impl.dart  # se criar abstração para token/uuid

test/app/modules/auth/
├── login_screen_test.dart
├── login_view_model_test.dart
└── ...auth_repository_test.dart   # se aplicável
```

## Observações técnicas

- **DioRestClient** já possui `setAuthToken()` e `clearAuthToken()` — usar após login e logout
- **Either:** `AuthRepository.login` retorna `Either<RepositoryException, LoginResponse>`; tratar com `Success`/`Failure`
- **Provider:** registrar `LoginViewModel` e `AuthStorage` (ou similar) no `MultiProvider` em `main.dart`
- **SharedPreferences:** o projeto já usa; criar chaves dedicadas para token e uuid (ex.: `auth_token`, `auth_user_id`)
- **HomeViewModel.login:** remover ou adaptar o uso de `print` (viola security-and-secrets); migrar fluxo de login para `LoginViewModel`
- **UserResponse:** a API retorna `user.id`; o modelo usa `uuid` — mapear em `fromMap`: `uuid: map['id'] ?? map['uuid'] ?? ''`

## Checklist final

- [ ] Módulo auth criado com `login_screen.dart` e `login_view_model.dart`
- [ ] Estados com enum (ex.: `LoginState`)
- [ ] Persistência de token e uuid via SharedPreferences
- [ ] Token aplicado no Dio para requisições autenticadas
- [ ] Navegação para HomePage em sucesso
- [ ] Mensagem de erro em falha (TopSnackBarService)
- [ ] `InitialRoute` ou fluxo inicial atualizado com estados de auth
- [ ] UserResponse mapeando `id` → `uuid`
- [ ] AuthRepositoryImpl revisado e em conformidade com padrões
- [ ] Widget tests e unit tests criados
- [ ] `dart analyze` e `flutter test` passando
- [ ] Sem `print` em produção; sem dados sensíveis em logs

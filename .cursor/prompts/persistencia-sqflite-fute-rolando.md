# Prompt: Persistência com sqflite e fluxo “Fute Rolando”

## Objetivo

Implementar persistência local com **sqflite** para não perder estado nem dados quando o aplicativo for para segundo plano ou for fechado. Controlar o fluxo entre a tela de configuração (HomePage) e a tela de times (ListTimePage) por meio da variável **fute_rolando**.

---

## Ordem de implementação (passo a passo)

### 1. Dependência e preparação

- Adicionar no `pubspec.yaml` a dependência **sqflite** (e, se necessário, `path`/`path_provider` para o caminho do banco).
- Garantir que o projeto continue passando em `dart analyze` e nos testes existentes.

### 2. Camada de dados: banco e singleton

- Criar um **Database Singleton** (ex.: classe que abre o banco uma vez e expõe `Future<Database> get database` ou método estático equivalente).
- Usar `path_provider` (ou equivalente) para diretório de documentos do app e abrir o arquivo `.db` em modo single instance.
- Definir e executar **migrations** para criar/atualizar as tabelas:
  - **nomes**: id (PK), nome (TEXT), ordem (INTEGER opcional).
  - **divided_lists** (ou equivalente): id (PK), dados das listas (ex.: JSON ou tabela normalizada; alinhar ao formato atual `List<List<String>>`).
  - **historico**: id (PK), snapshot do estado (ex.: JSON de `List<List<List<String>>>` ou estrutura que represente o histórico de undo), ordem/timestamp para restaurar na ordem correta.
- Garantir que o Singleton seja testável (ex.: injeção do caminho do DB em testes).

### 3. Domain: contratos (interfaces) de repositório

- Manter e usar a interface existente **DividedListsRepository** em `lib/app/domain/repositories/`.
- Criar interfaces em **domain** (sem depender de sqflite/flutter):
  - Contrato para **lista de nomes** (ex.: `AllNamesRepository`): load/save `List<String>`.
  - Contrato para **histórico** (ex.: `HistoryRepository`): load/save estrutura que represente `List<List<List<String>>>` (undo stack).
- Opcional: contrato para **fute_rolando** (ex.: `FuteRolandoRepository` ou `AppStateRepository`) com load/save de um `bool`, se for persistir esse valor no mesmo DB.
- Garantir que **domain** não importe sqflite nem implementações concretas de data.

### 4. Data: implementações com sqflite

- Implementar os repositórios em **data** (ex.: `lib/app/data/repositories/`):
  - **SqfliteDividedListsRepository** (ou nome equivalente) implementando `DividedListsRepository`, usando o Singleton do DB e as tabelas definidas.
  - Implementação para lista de nomes usando a tabela de nomes.
  - Implementação para histórico usando a tabela de historico.
  - Se houver contrato para `fute_rolando`, implementar com sqflite (ex.: tabela key-value ou coluna única).
- Manter **SharedPrefsDividedListsRepository** existente até que a migração esteja estável; depois a decisão pode ser usar só sqflite ou manter os dois (conforme regra de negócio).
- DTOs e serialização (JSON, etc.) devem ficar apenas na camada **data**.

### 5. Estado global “fute_rolando” e roteamento inicial

- Introduzir uma variável/estado **fute_rolando**:
  - **true**: fluxo inicia (ou volta) em **HomePage** com todas as funcionalidades atuais (adicionar nomes, quantidade por time, botão Sortear, etc.).
  - **false**: fluxo vai para **ListTimePage** carregando do banco o **último estado salvo**: `dividedLists` e **historico** (pilha de undo).
- Onde guardar `fute_rolando`: um **ChangeNotifier** (ou equivalente) que:
  - Carregue o valor inicial do repositório (sqflite ou SharedPreferences).
  - Exponha `bool get futeRolando` e um método para setar (ex.: `setFuteRolando(bool value)`), persistindo ao alterar.
- No **main** ou widget raiz: decidir a rota inicial com base em `fute_rolando`:
  - Se `true` → exibir **HomePage**.
  - Se `false` → exibir **ListTimePage** (após garantir que o ViewModel já carregou do banco o estado: dividedLists + historico).

### 6. HomePage: botão Sortear

- No botão **Sortear** em `lib/app/modules/home/home_page.dart`:
  - Antes (ou junto) do `pushReplacement` para **ListTimePage**, setar **fute_rolando** para **false** e persistir.
  - Manter a lógica atual de divisão de listas (ex.: chamar `viewModel.divideList()` o número de vezes já usado) e qualquer persistência já existente das listas.
  - Garantir que, ao abrir a app novamente com `fute_rolando == false`, o usuário caia em **ListTimePage** com o último estado.

### 7. ListTimePage: AppBar e botão “voltar” ao fluxo de configuração

- Em `lib/app/modules/home/page/list_time_page.dart`, na **AppBar**, adicionar um **IconButton** (ex.: ícone de “voltar” ou “home”) que:
  - Seta **fute_rolando** para **true** e persiste.
  - Navega para **HomePage** (ex.: `pushReplacement` ou rota inicial), de forma que na próxima abertura do app o fluxo comece na HomePage.

### 8. HomeViewModel e repositórios

- **HomeViewModel** deve usar os repositórios via interfaces (já usa `DividedListsRepository`):
  - Carregar **dividedLists** e **historico** do banco ao iniciar quando for o fluxo “fute não rolando” (ListTimePage).
  - Persistir **dividedLists** e **historico** nas operações já existentes (undo, novo time, mover, adicionar/remover nome, etc.) usando as implementações sqflite.
  - Se a lista de nomes for persistida, carregar em `_loadLists` (ou método equivalente) e manter `_allNames` sincronizada com o repositório de nomes.
- Manter todas as funcionalidades atuais: undo (Ctrl+z), novo time, mover time, adicionar/remover nome em lista, quantidade por time, etc.

### 9. Testes

- **Testes unitários** para cada novo repositório (sqflite):
  - Usar DB em memória ou arquivo temporário (ex.: `in_memory` do sqflite) nos testes.
  - Cobrir: load vazio, save + load, sobrescrita, múltiplas listas e histórico.
- **Testes de widget** (opcional mas recomendado):
  - Garantir que, com `fute_rolando == false`, a tela inicial seja ListTimePage e que os dados carregados do banco apareçam.
  - Garantir que o IconButton na AppBar da ListTimePage seta `fute_rolando` para true e leva à HomePage.
- Manter e adaptar testes existentes (ex.: `SharedPrefsDividedListsRepository`) se houver migração para sqflite; garantir que todos passem.

### 10. Integração final e regras do projeto

- Seguir o padrão de arquitetura do projeto: **Presentation** (páginas, ViewModels) → **Domain** (interfaces) ← **Data** (implementações, sqflite).
- Database como **Singleton**; repositórios com **interfaces** em domain e implementações em data.
- Não fazer commits; não adicionar comentários desnecessários.
- Garantir que `dart format` e `dart analyze` (e lints do projeto) estejam ok.

---

## Resumo do que deve existir ao final

| Item | Onde |
|------|------|
| Dependência sqflite (e path_provider se necessário) | pubspec.yaml |
| Database Singleton | lib/app/data/ (ex.: database/) |
| Tabelas: nomes, divided_lists, historico (e opcional fute_rolando) | Migrations do Singleton |
| Interfaces: DividedListsRepository (existente), AllNamesRepository, HistoryRepository (e opcional FuteRolando) | lib/app/domain/repositories/ |
| Implementações sqflite dos repositórios | lib/app/data/repositories/ |
| Estado fute_rolando (ChangeNotifier + persistência) | Provider no main; uso em HomePage e ListTimePage |
| Roteamento inicial por fute_rolando | main ou widget raiz |
| Botão Sortear → fute_rolando = false | home_page.dart |
| IconButton na AppBar da ListTimePage → fute_rolando = true | list_time_page.dart |
| HomeViewModel carregando/salvando dividedLists + historico (e nomes) via repositórios | home_view_model.dart |
| Testes unitários (repositórios) e widgets (fluxo) | test/ |

---

## Referências rápidas no código atual

- **HomePage**: `lib/app/modules/home/home_page.dart` — botão Sortear, campos nome e jogadores por time.
- **ListTimePage**: `lib/app/modules/home/page/list_time_page.dart` — lista de times, undo, novo time, AppBar com `ButtonImpaPar`.
- **HomeViewModel**: `lib/app/modules/home/home_view_model.dart` — `_allNames`, `_dividedLists`, `_history`, `DividedListsRepository`, `_loadLists`, `_saveLists`, `divideList`, `undoLastChange`, etc.
- **DividedListsRepository**: `lib/app/domain/repositories/divided_lists_repository.dart`.
- **Implementação atual**: `lib/app/data/repositories/shared_prefs_divided_lists_repository.dart`.
- **main**: `lib/main.dart` — MultiProvider, rota inicial `/` → HomePage.
- **Arquitetura**: `.cursor/rules/flutter-clean-architecture.mdc`.

---

## Não fazer

- Commits.
- Comentários desnecessários.
- Implementar antes da aprovação do responsável pelo repositório.

# Plano de migração: GetX → Provider + ChangeNotifier

Documento gerado a partir do estudo das camadas do **appfut**. Objetivo: análise, proposta de estrutura e checklist priorizado para migração.

---

## 1. Mapa das camadas atuais

### 1.1 Por arquivo / responsabilidade

| Arquivo | UI | Estado (GetX) | Persistência | Regras de negócio | Navegação / Get |
|--------|----|----------------|--------------|-------------------|------------------|
| **lib/main.dart** | `GetMaterialApp`, `HomePage` | — | — | — | `initialBinding: HomeBindings()` |
| **home_bindings.dart** | — | DI: `Get.put(HomeController())` | — | — | — |
| **home_controller.dart** | — | `GetxController`, `RxList`/`RxInt`/`RxBool`, `Obx` (consumido nas páginas) | `loadLists()`, `saveLists()` (SharedPreferences) | Divisão, undo, reordenar, CRUD listas, sorteio, timers (time1/time2) | `Get.back()` em `removeItemFromList`, `addNameFromList` |
| **home_page.dart** | Scaffold, campo nome, botão SORTEAR, `AmountPersonsPage` | `GetView<HomeController>`, `controller.*` | — | — | `Get.off(const ListTimePage())` |
| **page/list_time_page.dart** | Scaffold, placar Time01/02, cards dos times, botões Ctrl+z e Novo Time, diálogos | `GetView`, `Obx` (time1, time2, dividedLists) | — | — | `Get.back()` em diálogos; **`Get.height`** (altura do Column) |
| **page/amount_persons_page.dart** | Textos total/adicionados | `GetView`, `Obx` (allNames) | — | — | — |
| **page/button_add_nome.dart** | FAB | — | — | — | — |
| **page/button_delete.dart** | IconButton | — | — | — | **`Get.dialog`**, **`Get.back()`** |
| **page/button_impa_par.dart** | IconButton (números) | `GetView`, `Obx` (isLoading, sort) | — | — | **`Get.back()`** no dialog |
| **page/text_button_cancel.dart** | TextButton | — | — | — | — |
| **widgets/title_time_widget.dart** | Text (título do time) | — | — | — | — |
| **count_down_timer_page.dart** | Timer countdown (stop_watch_timer) | StatefulWidget (estado local) | — | — | — |
| **core/form_helper.dart** | — | — | — | — | Extensão `unfocus()` em `BuildContext` |

### 1.2 Acoplamento direto a Get

- **Get.back():** `home_controller.dart` (2x), `list_time_page.dart` (2x), `button_delete.dart` (1x), `button_impa_par.dart` (1x).
- **Get.dialog():** `button_delete.dart` (AlertDialog.adaptive).
- **Get.off():** `home_page.dart` (navega para `ListTimePage`).
- **Get.height:** `list_time_page.dart` (altura do `SizedBox` que envolve a lista de cards).
- **Get.put / Bindings:** `home_bindings.dart`; consumo via `GetView<HomeController>` e `controller` em todas as páginas que estendem `GetView`.
- **Obx():** em `list_time_page`, `amount_persons_page`, `button_impa_par` (reação a `time1`, `time2`, `dividedLists`, `allNames`, `isLoading`, `sort`).

### 1.3 Regras de negócio hoje no HomeController (resumo)

- **Listas:** `allNames`, `dividedLists`; divisão em chunks de 5; embaralhar e dividir.
- **Persistência:** carregar/salvar `dividedLists` em SharedPreferences (chave `dividedLists`), JSON.
- **Histórico/undo:** `history`, `saveCurrentState()`, `undoLastChange()`.
- **Reordenação:** `items` (50 itens), `onReorder()`; `moveListToEnd(index)` (mover lista para o fim e redistribuir para listas com &lt; 5).
- **CRUD:** `addNameToList`, `createNewListWithName`, `createNewList`, `clearLists`, `removeItemFromList`, `addNameFromList`; `areAllListsFull()`.
- **Sorteio:** `generateRandomNumber()` (loading 2s, fórmula do `sort`).
- **Timers:** `time1`, `time2`, `countTime01()`, `countTime02()` (contagem manual no placar).
- **Cores:** `cardColors` (lista fixa para os cards).

---

## 2. Proposta de nova estrutura

### 2.1 Camadas e responsabilidades

- **Presentation:** apenas UI e View Models (ChangeNotifier). View Models orquestram use cases/repositórios e expõem estado para a UI; sem regras de negócio pesadas.
- **Domain:** entidades (ex.: “lista de times” como tipo), contratos de repositório (interface para persistência das listas). Use cases opcionais para regras puras (ex.: “dividir lista em chunks de 5”, “undo”) se quiser máxima testabilidade.
- **Data:** implementação do repositório (SharedPreferences), DTO/serialização JSON apenas aqui.

### 2.2 Árvore de pastas proposta

```
lib/
├── main.dart                          # MaterialApp + MultiProvider
├── app/
│   ├── core/
│   │   └── form_helper.dart           # mantém (extensão unfocus)
│   ├── data/
│   │   └── repositories/
│   │       ├── divided_lists_repository.dart   # interface (contrato)
│   │       └── shared_prefs_divided_lists_repository.dart  # implementação
│   ├── domain/
│   │   ├── entities/
│   │   │   └── divided_lists.dart      # tipo/entidade se fizer sentido (ex. value object)
│   │   └── repositories/
│   │       └── divided_lists_repository.dart  # contrato (abstract class)
│   └── modules/
│       └── home/
│           ├── home_view_model.dart   # ChangeNotifier, consome repo/use cases
│           ├── home_page.dart
│           ├── count_down_timer_page.dart
│           ├── page/
│           │   ├── list_time_page.dart
│           │   ├── amount_persons_page.dart
│           │   ├── button_add_nome.dart
│           │   ├── button_delete.dart
│           │   ├── button_impa_par.dart
│           │   └── text_button_cancel.dart
│           └── widgets/
│               └── title_time_widget.dart
```

- **Injeção:** no `main.dart`, `MultiProvider` com:
  - `ChangeNotifierProvider<HomeViewModel>(create: ...)`
  - Repositório (ex.: `Provider<DividedListsRepository>`) se for acessado diretamente por mais de um View Model no futuro; caso contrário o View Model pode receber o repositório no construtor e ser fornecido via `ChangeNotifierProvider`.
- **Rotas:** manter rotas diretas com `Navigator.pushReplacement` / `Navigator.push` e `pop`; ou, se preferir, rotas nomeadas com `MaterialApp.routes` e Provider no topo (acima das rotas) para o mesmo `HomeViewModel` estar disponível em todas as telas do módulo.

### 2.3 Onde ficam as regras

- **View Model (HomeViewModel):** orquestração; chama repositório (load/save), use case de “dividir listas” e “undo”; expõe estado (listas, time1, time2, isLoading, sort, etc.) e métodos de ação (add name, create list, remove item, etc.). Não contém lógica de serialização nem acesso direto a SharedPreferences.
- **Repositório (data):** `loadLists()`, `saveLists()`; contrato no domain retorna/aceita `List<List<String>>` (ou entidade definida no domain).
- **Use cases (domain, opcional):** “DivideListUseCase” (embaralhar + chunks de 5), “UndoUseCase” (aplicar último estado do histórico); “MoveListToEndUseCase” (regra de redistribuição). Se não criar use cases, essa lógica pode ficar no repositório ou em um “service” do domain, desde que não fique na UI nem no View Model pesado.
- **Modelos:** entidade “listas divididas” pode ser `List<List<String>>` ou um tipo nomeado no domain; DTO só em data para JSON.

---

## 3. Plano de migração das regras de negócio

| Responsabilidade atual (HomeController) | Camada destino | Observação |
|----------------------------------------|----------------|------------|
| Carregar/salvar listas (SharedPreferences, JSON) | **Data:** implementação do repositório | Contrato (interface) no domain. |
| Dividir lista (embaralhar + chunks de 5) | **Domain:** use case ou função pura no repositório | View Model chama use case/repo e atualiza estado. |
| Histórico e undo | **Domain:** use case ou lógica no repo; estado “history” no View Model | View Model mantém `history` e chama save após undo. |
| Reordenar lista de 50 itens (`onReorder`) | **View Model** ou domain | Pode permanecer no View Model se for só estado de UI; se for regra reutilizável, domain. |
| `moveListToEnd` (redistribuir para listas &lt; 5) | **Domain:** use case ou serviço | View Model chama e depois atualiza estado e persiste. |
| CRUD listas (add, create, clear, remove, addNameFromList) | **View Model** + repositório | View Model orquestra; persistência via repo. |
| `areAllListsFull()` | **View Model** (getter) ou domain | Getter simples pode ficar no View Model. |
| Sorteio (loading + delay + fórmula) | **View Model** ou domain use case | Fórmula pode ser função pura em domain; View Model dispara e expõe isLoading/sort. |
| time1 / time2 (contagem manual) | **View Model** | Estado de apresentação do placar. |
| cardColors | **View Model** ou constante em core | Lista fixa; pode ficar no View Model. |
| nameController, minutosController | **View Model** ou página | Manter no View Model para compartilhar entre telas; dispose no View Model. |

---

## 4. Substituições GetX → Flutter / Provider

| GetX | Substituição |
|------|----------------|
| **Estado:** `RxList`, `RxInt`, `RxBool`, `.obs` | Listas e campos mutáveis no **ChangeNotifier**; `notifyListeners()` após alterações. |
| **UI:** `Obx(() => ...)` | `Consumer<HomeViewModel>`, ou `context.watch<HomeViewModel>()` onde precisar rebuild, ou `context.read<HomeViewModel>()` só para ação sem rebuild. |
| **UI:** `GetView<HomeController>` + `controller` | Widgets recebem o View Model via `context.watch`/`context.read` ou herdam de um widget que injeta (ex. `Consumer`). |
| **Navegação:** `Get.off(const ListTimePage())` | `Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const ListTimePage()))` ou rotas nomeadas. |
| **Navegação:** `Get.back()` | `Navigator.of(context).pop()`. |
| **DI:** `HomeBindings`, `Get.put(HomeController())` | `MultiProvider` no `main.dart` com `ChangeNotifierProvider<HomeViewModel>(create: (context) => HomeViewModel(...))`. Repositório via `Provider` ou injetado no create do View Model. |
| **Dialog:** `Get.dialog(...)` | `showDialog(context: context, builder: ...)` (ou `showAdaptiveDialog`). |
| **Altura:** `Get.height` | `MediaQuery.of(context).size.height` (ou `MediaQuery.sizeOf(context).height`). |

---

## 5. Estratégia de testes

- **Unit – repositório:** teste da implementação SharedPreferences do repositório com mock de `SharedPreferences` (ex.: `shared_preferences` fake ou package de mock); salvar/carregar listas e formato JSON.
- **Unit – use cases (se existirem):** testes puros com entradas/saídas conhecidas (ex.: dividir lista de 12 nomes → 3 listas de 5, 5, 2).
- **Unit – View Model:** mock do repositório (e use cases, se houver); testar: load ao init, save após add/remove/undo/divide, estado de loading/sort no sorteio, time1/time2. Não usar SharedPreferences real.
- **Widget:** telas que dependem do estado: ex. `HomePage`, `ListTimePage`, `AmountPersonsPage`; injetar `HomeViewModel` com `ChangeNotifierProvider` em teste e disparar ações (tap em SORTEAR, adicionar nome, etc.) e verificar textos ou widgets esperados. Evitar navegação real se possível (mockar `Navigator` ou testar apenas o conteúdo da tela).
- **Ordem sugerida:** (1) Contrato e implementação do repositório + testes do repositório. (2) Use cases (se criados) + testes. (3) HomeViewModel + testes unitários. (4) Trocar app para Provider e migrar páginas. (5) Widget tests das telas críticas. (6) Remover Get e rodar `flutter test`.

---

## 6. Checklist de implementação em ordem de prioridade

1. **Domain – contrato do repositório**  
   Criar em `lib/app/domain/repositories/` a interface (abstract class) do repositório de listas divididas: ex. `Future<List<List<String>>> load()`, `Future<void> save(List<List<String>> lists)`.

2. **Data – implementação do repositório**  
   Criar `SharedPrefsDividedListsRepository` em `lib/app/data/repositories/` que implementa o contrato, usa SharedPreferences e JSON (chave `dividedLists`). Escrever unit tests com mock de SharedPreferences.

3. **Domain – use cases (opcional)**  
   Se adotar use cases: criar “DivideListUseCase”, “UndoUseCase” (e “MoveListToEnd” se extrair); testes unitários com entradas/saídas fixas.

4. **Presentation – HomeViewModel**  
   Criar `HomeViewModel` extends `ChangeNotifier`: estado (listas, time1, time2, sort, isLoading, history, nameController, etc.); métodos que delegam ao repositório e use cases; `notifyListeners()` nas mudanças. Injetar repositório (e use cases) no construtor. Não usar Get.

5. **main.dart – Provider e MaterialApp**  
   Trocar `GetMaterialApp` por `MaterialApp`. Usar `MultiProvider` com `ChangeNotifierProvider<HomeViewModel>` (e `Provider<DividedListsRepository>` se necessário). Remover `HomeBindings` e `initialBinding`.

6. **home_page.dart**  
   Remover `GetView<HomeController>`. Usar `context.read<HomeViewModel>()` para ações e `context.watch<HomeViewModel>()` onde precisar rebuild. Substituir `Get.off(const ListTimePage())` por `Navigator.pushReplacement(...)`.

7. **page/list_time_page.dart**  
   Remover `GetView` e `Obx`. Usar `Consumer<HomeViewModel>` ou `context.watch`/`read`. Substituir `Get.height` por `MediaQuery.of(context).size.height`. Substituir `Get.back()` por `Navigator.of(context).pop()`.

8. **page/amount_persons_page.dart**  
   Remover `GetView` e `Obx`; usar `context.watch<HomeViewModel>()` e acessar getters do View Model.

9. **page/button_impa_par.dart**  
   Remover `GetView` e `Obx`; usar `context.read`/`watch<HomeViewModel>()` e `showAdaptiveDialog`; fechar dialog com `Navigator.pop(context)`.

10. **page/button_delete.dart**  
    Substituir `Get.dialog` por `showDialog`/`showAdaptiveDialog` e `Get.back()` por `Navigator.of(context).pop()`.

11. **home_controller.dart – Get.back()**  
    Nos métodos que chamam `Get.back()` (`removeItemFromList`, `addNameFromList`), receber `BuildContext` como parâmetro (ou um callback `void Function() closeDialog`) e chamar `Navigator.of(context).pop()` no View Model ou na página que invoca o método.

12. **Remover dependência Get**  
    Remover `get` do `pubspec.yaml`, apagar `home_bindings.dart`, eliminar todos os imports de `get` e referências a Get. Garantir que nenhum `Obx`/`GetView`/`Get.*` reste.

13. **Testes unitários – View Model**  
    Implementar testes do `HomeViewModel` com repositório mockado (e use cases mockados se existirem).

14. **Testes de widget**  
    Implementar widget tests para `HomePage`, `ListTimePage` (e outros que forem críticos), injetando `HomeViewModel` via `ChangeNotifierProvider` e verificando comportamento.

15. **Revisão e regras do projeto**  
    Atualizar `.cursor/rules/state-management.mdc` e `.cursor/rules/dependency-injection.mdc` para Provider; revisar `flutter_custom_lint`/`analysis_options` e rodar `dart analyze` e `flutter test`.

---

## Referências

- `.cursor/rules/flutter-clean-architecture.mdc`
- `.cursor/rules/project-structure.mdc`
- `.cursor/rules/state-management.mdc` (atual hoje para GetX)
- `.cursor/rules/dependency-injection.mdc` (atual hoje para Bindings)
- `.cursor/rules/testing-standards.mdc`
- `.cursor/rules/dart-coding-standards.mdc`

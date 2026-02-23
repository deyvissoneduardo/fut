# Prompt: Migração de GetX para Provider + ChangeNotifier

## Contexto

Este prompt deve ser usado para **estudar e analisar** todas as camadas do projeto **appfut** e elaborar um plano de migração de **GetX** para **Provider** com **ChangeNotifier**, sem implementar de imediato. O resultado (análise, plano e checklist) serve para revisão antes da implementação.

---

## Estado atual do projeto (resumo da análise)

### Estrutura
- **Entry:** `lib/main.dart` — `GetMaterialApp`, `initialBinding: HomeBindings()`, rota inicial `/`, `HomePage`.
- **Módulo único:** `lib/app/modules/home/` com:
  - `home_controller.dart` — `GetxController` com estado reativo (RxList, RxInt, RxBool, etc.), persistência em SharedPreferences, regras de negócio (dividir listas, undo, reordenar, timers).
  - `home_bindings.dart` — `Get.put(HomeController())`.
  - `home_page.dart` — `GetView<HomeController>`, campo de nome, botão SORTEAR (navega para `ListTimePage`), `AmountPersonsPage`.
  - `page/`: `list_time_page.dart`, `amount_persons_page.dart`, `button_add_nome.dart`, `button_delete.dart`, `button_impa_par.dart`, `text_button_cancel.dart`.
  - `count_down_timer_page.dart`, `widgets/title_time_widget.dart`.
- **Core:** `lib/app/core/form_helper.dart`.
- **Dependências:** `get: ^4.7.3`, `shared_preferences`, `stop_watch_timer`.
- **Regras do projeto:** Clean Architecture (orientação), estrutura por feature, state-management e DI hoje baseados em GetX (ver `.cursor/rules/`).

### Uso de GetX identificado
- **Estado:** `GetxController`, `RxList<String>`, `RxList<List<String>>`, `RxInt`, `RxBool`, `.obs`, `Obx()`.
- **UI:** `GetView<HomeController>`, `controller.xxx` em várias páginas.
- **Navegação:** `Get.off()`, `Get.back()`.
- **DI:** `HomeBindings`, `Get.put(HomeController())`.
- **Utilitários:** `Get.dialog()`, `Get.height`.

### Regras de negócio no controller
- Lista de nomes (`allNames`), listas divididas em times de 5 (`dividedLists`).
- Persistência: `loadLists()`, `saveLists()` (SharedPreferences, chave `dividedLists`).
- Divisão: `divideList()` — embaralha e divide em chunks de 5.
- Histórico/undo: `saveCurrentState()`, `undoLastChange()`.
- Reordenação: `onReorder()` (lista de 50 itens), `moveListToEnd()`.
- CRUD de listas: `addNameToList()`, `createNewListWithName()`, `createNewList()`, `clearLists()`, `removeItemFromList()`, `addNameFromList()`.
- Sorteio: `generateRandomNumber()` (loading + delay 2s).
- Timers: `time1`, `time2`, `countTime01()`, `countTime02()`; `tempoRestante`, `time` (count down).

### Testes
- Não há testes em `test/` atualmente. Padrões definidos em `.cursor/rules/testing-standards.mdc`.

---

## Objetivo do estudo

Elaborar um **plano de migração** e um **checklist de implementação em ordem de prioridade** que permitam:

1. **Migrar de GetX para Provider com ChangeNotifier**, mantendo o comportamento atual do app.
2. **Adotar arquitetura View Model:** camada de apresentação com View Models (ChangeNotifier) que consomem domain/use cases e repositórios, sem lógica de negócio na UI.
3. **Criar camada de models** quando fizer sentido (ex.: entidades para listas de times, DTOs apenas em data).
4. **Migrar todas as regras de negócio** para camadas adequadas (domain/use cases ou repositórios), com View Models apenas orquestrando e expondo estado para a UI.
5. **Criar testes** (unitários e widget) que atendam à nova arquitetura e garantir que a bateria de testes assegure o funcionamento esperado.

---

## O que deve ser entregue (análise/plano)

1. **Mapa das camadas atuais**
   - Listar cada arquivo/trecho relevante e classificar: UI, estado (GetX), persistência, regras de negócio, navegação.
   - Indicar onde hoje há acoplamento a Get (Get.back, Get.dialog, Get.height, etc.).

2. **Proposta de nova estrutura**
   - Onde ficarão: View Models (ChangeNotifier), models/entidades, repositórios (contratos e implementações), use cases (se houver).
   - Como ficará a árvore de pastas (ex.: `lib/app/modules/home/` com `home_view_model.dart`, `page/`, `widgets/`; `lib/app/domain/` ou `lib/app/data/` se for criado).
   - Onde injetar Provider (MaterialApp, rotas).

3. **Plano de migração das regras de negócio**
   - Para cada responsabilidade do `HomeController`: em qual camada deve ficar (view model só orquestração; persistência em repositório; regras puras em use case ou no repositório, conforme Clean Architecture do projeto).
   - Como separar: carregar/salvar listas, dividir listas, undo, reordenar, CRUD de listas, sorteio, timers.

4. **Substituições GetX → Flutter/Provider**
   - Estado: Rx* + Obx → ChangeNotifier + Consumer/context.watch/context.read.
   - Navegação: Get.off/Get.back → Navigator.pushReplacement/Navigator.pop (ou rotas nomeadas com Provider no topo).
   - DI: Bindings → Provider/MultiProvider (quem fornece o View Model e repositórios).
   - Dialog/altura: Get.dialog → showDialog; Get.height → MediaQuery.of(context).size.height.

5. **Estratégia de testes**
   - Quais unit tests criar (View Model, use cases, repositórios) e com quais mocks (ex.: SharedPreferences).
   - Quais widget tests criar (telas ou widgets que dependem do estado).
   - Ordem sugerida para escrever os testes (ex.: primeiro repositório e regras, depois View Model, depois widgets).

6. **Checklist de implementação em ordem de prioridade**
   - Lista numerada e ordenada de tarefas para implementar a migração (ex.: 1. Criar modelos/entidades; 2. Contrato do repositório; 3. Implementação repositório; 4. View Model; 5. Trocar MaterialApp e DI; 6. Migrar páginas uma a uma; 7. Testes unitários; 8. Testes de widget; 9. Remover Get e ajustes finais).
   - Cada item deve ser acionável e claro.

---

## Restrições

- **Não** criar commits.
- **Não** criar comentários desnecessários no código (apenas os estritamente úteis para a migração ou documentação de API pública).
- O resultado deste prompt é **somente análise e plano**; a implementação será feita depois da sua revisão.

---

## Referências no repositório

- `.cursor/rules/flutter-clean-architecture.mdc` — camadas e dependências.
- `.cursor/rules/project-structure.mdc` — estrutura de pastas e convenções.
- `.cursor/rules/state-management.mdc` — hoje GetX; será atualizado para Provider.
- `.cursor/rules/dependency-injection.mdc` — hoje Bindings; será Provider.
- `.cursor/rules/testing-standards.mdc` — padrões de testes.
- `.cursor/rules/dart-coding-standards.mdc` — estilo e boas práticas Dart.

Ao executar este prompt, o agente deve **estudar todos os arquivos das camadas envolvidas** (lib/app/modules/home, main.dart, core) e produzir o **documento de análise e plano** (em markdown no próprio `.cursor/prompts/`), além do **checklist priorizado** para implementação.

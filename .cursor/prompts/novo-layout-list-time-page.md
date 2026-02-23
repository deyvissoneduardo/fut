# Prompt: Novo layout da ListTimePage (Material 3, tema escuro agradável)

## Objetivo

Redesenhar a tela **ListTimePage** e seus widgets dependentes seguindo **Material 3** e boas práticas de UI/UX, com foco em usabilidade e experiência do usuário. O resultado deve usar **tema escuro**, porém mais agradável aos olhos (contraste suave, superfícies bem definidas, hierarquia visual clara).

---

## Escopo dos arquivos

- **Principal:** `lib/app/modules/home/page/list_time_page.dart`
- **Dependentes a alinhar ao novo layout/tema:**
  - `lib/app/modules/home/page/button_impa_par.dart` (botão ímpar/par na AppBar; diálogo de resultado)
  - `lib/app/modules/home/count_down_timer_page.dart` (cronômetro: display, campo de minutos, botões Start/Stop/Reset/Zerar)
  - `lib/app/modules/home/widgets/title_time_widget.dart` (títulos dos cards: "Jogando Time 01", "Jogando Time 02", "Primeira", etc.)
- **Referência de cores/estado:** `HomeViewModel.cardColors` em `lib/app/modules/home/home_view_model.dart` (lista de cores dos cards); pode ser adaptada para tons que funcionem bem no tema escuro.

---

## Requisitos de design (Material 3 e tema escuro agradável)

### 1. Tema e cores

- Usar **Material 3** (`ThemeData` com `useMaterial3: true`) e **esquema escuro** (`ColorScheme.dark` ou customizado).
- **Tema escuro agradável:** evitar preto puro (#000) e cinza muito escuro; preferir fundos como `surface` em tons de cinza-azulado ou neutros (ex.: #1C1B1F, #2B2930) e **elevação/surfaces** com contraste sutil para hierarquia.
- **Contraste:** texto em `onSurface`/`onSurfaceVariant` legível; botões e ícones com estados de foco/hover/pressed visíveis.
- **Acessibilidade:** garantir contraste mínimo para texto e ícones (WCAG quando aplicável).

### 2. Scaffold e AppBar

- **AppBar:** estilo Material 3 (elevação sutil ou sem elevação, `surfaceTint` adequado); ícone de voltar (Home) e ação ímpar/par alinhados ao tema.
- **Body:** fundo usando `Theme.of(context).colorScheme.surface` (ou `scaffoldBackgroundColor` do tema), sem cores hardcoded (ex.: remover `Color(0xFF424141)` fixo).

### 3. Área de conteúdo

- **Cronômetro (CountDownTimerPage):** integrar visualmente ao tema; display do tempo em destaque (tipografia grande, cor primária ou onSurface); campo "Digite os minutos" como `OutlinedButton`/`FilledButton` ou `TextField` com estilo M3; botões Start/Stop/Reset/Zerar como **FilledButton** / **FilledTonalButton** / **OutlinedButton** conforme hierarquia (ação primária = preenchido, secundárias = tonal ou outline), com ícones e labels claros.
- **Ações rápidas (Desfazer / Novo Time):** usar componentes M3 (`FilledButton`, `FilledTonalButton`); evitar cores fixas (ex.: `Colors.black`, `Colors.blue`); usar `colorScheme.primary`, `colorScheme.secondary` ou `colorScheme.tertiary`.
- **Cards dos times:** manter a lógica de cores por time (índice % `cardColors`), mas ajustar as cores para **tonalidades que funcionem em fundo escuro** (ex.: variantes mais suaves ou `ColorScheme`-based); bordas arredondadas M3 (ex.: `ShapeBorder` com `RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))` ou M3 default); elevação/sombra sutil para separar do fundo.
- **ListTile / conteúdo do card:** título (TitleTimeWidget) com `textTheme.titleMedium` ou equivalente; subtítulo (nomes dos jogadores) com `textTheme.bodyMedium` e `onSurfaceVariant`; botões de ação (adicionar/remover jogador, mover para o final) como **IconButton** ou chips/botões M3, com feedback visual claro.

### 4. Diálogos

- **Remover nome / Adicionar nome:** usar `AlertDialog` ou `Dialog` com estilo M3 (superfície, bordas, botões `TextButton`/`FilledButton`); fundo e texto seguindo o tema escuro; sem cores fixas (ex.: `Color(0xFF424141)`).
- **Resultado ímpar/par (ButtonImpaPar):** mesmo critério; loading e texto do resultado alinhados ao tema.

### 5. Usabilidade e UX

- **Hierarquia visual:** título da tela ou seção (se houver), cronômetro em destaque, depois ações (Desfazer, Novo Time), depois lista de times em cards.
- **Toque e alvos:** áreas clicáveis com tamanho mínimo adequado (~48dp); espaçamento entre cards e entre botões para evitar toques acidentais.
- **Feedback:** estados de loading (ex.: ímpar/par) com `CircularProgressIndicator` usando cor do tema; snackbars/mensagens de sucesso já existentes podem manter o `SnackBar` com estilo M3.
- **Consistência:** ícones do Material Icons (ou M3 icons); mesma família de bordas e espaçamentos em toda a tela.

### 6. Código e boas práticas

- **Sem cores/estilos hardcoded:** usar `Theme.of(context).textTheme`, `Theme.of(context).colorScheme` e, se necessário, `Theme.of(context).elevatedButtonTheme` (ou componentes que já puxam o tema).
- **Const e performance:** usar `const` onde possível; manter widgets stateless quando não houver estado local.
- **Acessibilidade:** `Semantics` onde fizer sentido (ex.: labels para ícones); tamanhos de fonte escaláveis.
- **Padrões do projeto:** seguir `analysis_options.yaml`, Effective Dart e regras em `.cursor/rules` (Dart, commits, segurança).

---

## Ordem sugerida de implementação

1. **Tema:** garantir que o app usa `ThemeData(useMaterial3: true)` com `ColorScheme.dark` (ou esquema escuro customizado) em `MaterialApp`; se não existir, criar/ajustar em `main.dart` ou onde o tema é definido.
2. **ListTimePage:** trocar cores fixas por `colorScheme` e `textTheme`; ajustar AppBar, Padding e estrutura do body; refinar cards (cores, bordas, espaçamento).
3. **CountDownTimerPage:** aplicar tema (cores, TextField, botões M3); manter a mesma lógica de timer.
4. **ButtonImpaPar:** AppBar action e diálogo com tema; remover cores fixas.
5. **TitleTimeWidget:** usar `Theme.of(context).textTheme` e cor do tema (ex.: `colorScheme.onSurface`).
6. **Diálogos** (remover/adicionar nome) dentro de `list_time_page.dart`: estilo M3 e tema escuro.
7. **Revisão final:** rodar `dart analyze`, verificar contraste e gestos em dispositivo/emulador.

---

## Checklist de conclusão

- [ ] ListTimePage e dependentes sem cores hardcoded (exceto se documentado e necessário).
- [ ] Tema escuro aplicado e agradável (superfícies e contraste suaves).
- [ ] Componentes Material 3 (botões, cards, diálogos, AppBar) em uso.
- [ ] Cronômetro e ações (Desfazer, Novo Time) integrados ao novo visual.
- [ ] Diálogos (ímpar/par, adicionar/remover nome) com tema consistente.
- [ ] `dart analyze` sem erros; regras do projeto respeitadas.

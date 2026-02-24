import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:appfut/app/core/types/either.dart';
import 'package:appfut/app/domain/models/game/game_model.dart';
import 'package:appfut/app/modules/games/games_screen.dart';
import 'package:appfut/app/modules/games/games_view_model.dart';
import 'package:appfut/app/modules/games/selected_game_notifier.dart';

import '../../helpers/fake_game_repository.dart';

void main() {
  group('GamesScreen', () {
    late FakeGameRepository fakeRepo;
    late GamesViewModel viewModel;
    late SelectedGameNotifier selectedGameNotifier;

    setUp(() {
      fakeRepo = FakeGameRepository();
      viewModel = GamesViewModel(fakeRepo);
      selectedGameNotifier = SelectedGameNotifier();
    });

    Widget buildTestWidget() {
      return MultiProvider(
        providers: [
          ChangeNotifierProvider<GamesViewModel>.value(value: viewModel),
          ChangeNotifierProvider<SelectedGameNotifier>.value(
            value: selectedGameNotifier,
          ),
        ],
        child: MaterialApp(
          home: const GamesScreen(),
        ),
      );
    }

    testWidgets('estado loading exibe CircularProgressIndicator', (tester) async {
      fakeRepo.getGamesResult = Success(<GameModel>[]);
      fakeRepo.getGamesDelay = const Duration(seconds: 1);

      await tester.pumpWidget(buildTestWidget());
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('lista vazia exibe EmptyState', (tester) async {
      fakeRepo.getGamesResult = Success(<GameModel>[]);

      await tester.pumpWidget(buildTestWidget());
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('Nenhum jogo agendado'), findsOneWidget);
      expect(find.text('Toque no + para criar um novo jogo.'), findsOneWidget);
      expect(find.byIcon(Icons.sports_soccer), findsOneWidget);
    });

    testWidgets('exibe FAB para criar jogo', (tester) async {
      fakeRepo.getGamesResult = Success(<GameModel>[]);

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(find.byIcon(Icons.add), findsOneWidget);
    });

    testWidgets('tap no FAB abre dialog de criação', (tester) async {
      fakeRepo.getGamesResult = Success(<GameModel>[]);

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      expect(find.text('Novo jogo'), findsOneWidget);
      expect(find.text('Criar'), findsOneWidget);
      expect(find.text('Cancelar'), findsOneWidget);
    });

    testWidgets('botão Criar desabilitado sem data e hora', (tester) async {
      fakeRepo.getGamesResult = Success(<GameModel>[]);

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      final createButtons = find.widgetWithText(FilledButton, 'Criar');
      expect(createButtons, findsOneWidget);
      expect(
        tester.widget<FilledButton>(createButtons).onPressed,
        isNull,
      );
    });
  });
}

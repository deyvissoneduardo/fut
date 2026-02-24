import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/helpers/snackbar_service.dart';
import '../auth/auth_notifier.dart';
import 'games_view_model.dart';
import 'selected_game_notifier.dart';
import 'widgets/create_game_dialog.dart';
import 'widgets/game_list_tile.dart';

class GamesScreen extends StatefulWidget {
  const GamesScreen({super.key});

  @override
  State<GamesScreen> createState() => _GamesScreenState();
}

class _GamesScreenState extends State<GamesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GamesViewModel>().loadGames();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final selectedGameNotifier = context.watch<SelectedGameNotifier>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Jogos'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sair',
            onPressed: () async {
              final confirm = await showAdaptiveDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Sair'),
                  content: const Text('Deseja realmente sair da sua conta?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      child: const Text('Cancelar'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.of(ctx).pop(true),
                      child: const Text('Sair'),
                    ),
                  ],
                ),
              );
              if (confirm == true && context.mounted) {
                await context.read<AuthNotifier>().logout();
              }
            },
          ),
        ],
      ),
      body: Consumer<GamesViewModel>(
        builder: (context, viewModel, _) {
          final errorMessage = viewModel.errorMessage;
          if (errorMessage != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted && viewModel.errorMessage == errorMessage) {
                TopSnackBarService().showMessageError(context, errorMessage);
                viewModel.clearError();
              }
            });
          }

          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final games = viewModel.visibleGames;
          if (games.isEmpty) {
            return _EmptyState(colorScheme: colorScheme, theme: theme);
          }

          return RefreshIndicator(
            onRefresh: () => viewModel.loadGames(),
            child: ListView.builder(
              itemCount: games.length,
              itemBuilder: (context, index) {
                final game = games[index];
                return GameListTile(
                  game: game,
                  onEnterGame: () {
                    selectedGameNotifier.selectGame(game.id);
                  },
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateGameDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _showCreateGameDialog(BuildContext context) async {
    final created = await showAdaptiveDialog<bool>(
      context: context,
      builder: (context) => const CreateGameDialog(),
    );

    if (created == true && context.mounted) {
      TopSnackBarService().showMessageSuccess(context, 'Jogo criado!');
      context.read<GamesViewModel>().loadGames();
    }
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.colorScheme, required this.theme});

  final ColorScheme colorScheme;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.sports_soccer, size: 80, color: colorScheme.outline),
            const SizedBox(height: 24),
            Text(
              'Nenhum jogo agendado',
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Toque no + para criar um novo jogo.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

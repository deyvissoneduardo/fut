import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/exceptions/repository_exception.dart';
import '../../../core/helpers/snackbar_service.dart';
import '../../../domain/models/game/game_model.dart';
import '../games_view_model.dart';

class GameListTile extends StatefulWidget {
  const GameListTile({
    super.key,
    required this.game,
    required this.onEnterGame,
  });

  final GameModel game;
  final VoidCallback onEnterGame;

  @override
  State<GameListTile> createState() => _GameListTileState();
}

class _GameListTileState extends State<GameListTile> {
  bool _isReleasing = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateFormat = DateFormat('EEE, d \'de\' MMMM • HH:mm', 'pt_BR');
    final dateStr = dateFormat.format(widget.game.gameDate);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        title: Text(
          dateStr,
          style: theme.textTheme.titleMedium,
        ),
        subtitle: const SizedBox(height: 8),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Chip(
              label: Text(
                widget.game.released ? 'Liberado' : 'Aguardando',
                style: TextStyle(
                  fontSize: 12,
                  color: widget.game.released ? Colors.green : Colors.orange,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 8),
            if (widget.game.released)
              FilledButton(
                onPressed: () => widget.onEnterGame(),
                child: const Text('Entrar'),
              )
            else
              FilledButton(
                onPressed: _isReleasing ? null : () => _releaseGame(context),
                child: _isReleasing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Liberar'),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _releaseGame(BuildContext context) async {
    setState(() => _isReleasing = true);
    final viewModel = context.read<GamesViewModel>();
    final snackBar = TopSnackBarService();

    final result = await viewModel.releaseGame(widget.game.id);

    if (!mounted) return;
    setState(() => _isReleasing = false);

    result.when(
      onSuccess: (_) {
        snackBar.showMessageSuccess(context, 'Jogo liberado!');
        viewModel.loadGames();
      },
      onFailure: (RepositoryException e) {
        snackBar.showMessageError(context, e.message);
      },
    );
  }
}

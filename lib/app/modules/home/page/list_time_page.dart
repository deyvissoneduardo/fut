import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/helpers/snackbar_service.dart';
import '../count_down_timer_page.dart';
import '../fute_rolando_notifier.dart';
import '../home_page.dart';
import '../home_view_model.dart';
import '../widgets/title_time_widget.dart';
import 'button_impa_par.dart';

class ListTimePage extends StatelessWidget {
  const ListTimePage({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<HomeViewModel>();
    final message = TopSnackBarService();
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.home),
          onPressed: () async {
            viewModel.clearAllNames();
            await context.read<FuteRolandoNotifier>().setFuteRolando(true);
            viewModel;
            if (!context.mounted) return;
            Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(builder: (_) => const HomePage()),
            );
          },
        ),
        actions: const [ButtonImpaPar()],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              const CountDownTimerPage(),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        viewModel.undoLastChange();
                        message.showMessageSuccess(
                          context,
                          'Última ação desfeita',
                        );
                      },
                      icon: const Icon(Icons.undo, size: 20),
                      label: const Text(
                        'Desfazer',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        if (viewModel.areAllListsFull()) {
                          final name = viewModel.nameController.text.trim();
                          if (name.isNotEmpty) {
                            viewModel.createNewListWithName(name);
                            viewModel.nameController.clear();
                          } else {
                            viewModel.createNewList();
                          }
                        }
                      },
                      icon: const Icon(Icons.add, size: 20),
                      label: const Text(
                        'Novo Time',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              IntrinsicHeight(
                child: Column(
                  children: [
                    for (var i = 0; i < viewModel.dividedLists.length; i++)
                      _TimeCard(
                        index: i,
                        viewModel: viewModel,
                        message: message,
                        contentOnCardColor: colorScheme.onSurface,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimeCard extends StatelessWidget {
  const _TimeCard({
    required this.index,
    required this.viewModel,
    required this.message,
    required this.contentOnCardColor,
  });

  final int index;
  final HomeViewModel viewModel;
  final TopSnackBarService message;
  final Color contentOnCardColor;

  static const double _cardRadius = 12;
  static const double _actionSize = 48;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final list = viewModel.dividedLists[index];
    final cardColor =
        HomeViewModel.cardColors[index % HomeViewModel.cardColors.length];
    final canMoveDown = index == 0 || index == 1;

    return Card(
      key: ValueKey<int>(index),
      color: cardColor,
      elevation: 1,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_cardRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              spacing: 10,
              children: [
                Expanded(child: TitleTimeWidget(i: index)),
                IconButton(
                  onPressed: () => _showRemoveNameDialog(context),
                  icon: const Icon(Icons.remove_circle_outline, size: 35),
                  color: contentOnCardColor,
                  style: IconButton.styleFrom(
                    minimumSize: const Size(_actionSize, _actionSize),
                  ),
                ),
                if (list.length < viewModel.jogadoresPorTime)
                  IconButton(
                    onPressed: () => _showAddNameDialog(context),
                    icon: const Icon(Icons.add_circle_outline, size: 35),
                    color: contentOnCardColor,
                    style: IconButton.styleFrom(
                      minimumSize: const Size(_actionSize, _actionSize),
                    ),
                  ),
                if (canMoveDown)
                  InkWell(
                    onTap: () {
                      viewModel.moveListToEnd(index);
                      message.showMessageSuccess(
                        context,
                        'Time ${index + 1} movido para o final',
                      );
                    },
                    borderRadius: BorderRadius.circular(_cardRadius),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: const Icon(
                          Icons.arrow_downward,
                          color: Colors.black,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              list.join(', '),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: contentOnCardColor,
                fontSize: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showRemoveNameDialog(BuildContext context) {
    showAdaptiveDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remover Nome'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: viewModel.dividedLists[index]
              .asMap()
              .entries
              .map(
                (entry) => ListTile(
                  title: Text(entry.value),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () {
                      viewModel.removeItemFromList(index, entry.key);
                      Navigator.of(ctx).pop();
                    },
                  ),
                ),
              )
              .toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
  }

  void _showAddNameDialog(BuildContext context) {
    showAdaptiveDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Adicionar Nome'),
        content: TextField(
          controller: viewModel.nameController,
          decoration: const InputDecoration(labelText: 'Digite o nome'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              viewModel.addNameFromList(index);
              Navigator.of(ctx).pop();
            },
            child: const Text('Adicionar'),
          ),
        ],
      ),
    );
  }
}

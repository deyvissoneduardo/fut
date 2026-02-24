import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/helpers/snackbar_service.dart';
import '../../data/database/app_database.dart';
import '../auth/auth_notifier.dart';
import '../games/selected_game_notifier.dart';
import 'fute_rolando_notifier.dart';
import 'home_view_model.dart';
import 'page/amount_persons_page.dart';
import 'page/button_add_nome.dart';
import 'page/list_time_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<HomeViewModel>();
    final message = TopSnackBarService();
    const defaultBorder = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(10)),
      borderSide: BorderSide(color: Colors.blue, width: 2.0),
    );
    return Scaffold(
      backgroundColor: const Color(0xFF424141),
      appBar: AppBar(
        backgroundColor: const Color(0xFF424141),
        leading: IconButton(
          icon: const Icon(Icons.list, color: Colors.white),
          tooltip: 'Jogos',
          onPressed: () =>
              context.read<SelectedGameNotifier>().clearSelection(),
        ),
        title: const Icon(Icons.sports_soccer, color: Colors.white, size: 35),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            tooltip: 'Sair',
            onPressed: () async {
              final confirm = await showAdaptiveDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Sair'),
                  content: const Text(
                    'Deseja realmente sair da sua conta?',
                  ),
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
      floatingActionButton: ButtonAddNome(
        onPressed: () {
          final name = viewModel.nameController.text.trim();
          if (name.isNotEmpty) {
            viewModel.addNameToAllNames(name);
            viewModel.nameController.clear();
          }
        },
      ),
      body: Container(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          spacing: 15,
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: viewModel.nameController,
              cursorColor: Colors.white,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
              decoration: const InputDecoration(
                hintText: 'Adicione nome',
                hintStyle: TextStyle(color: Colors.white),
                border: defaultBorder,
                enabledBorder: defaultBorder,
                focusedBorder: defaultBorder,
                errorBorder: defaultBorder,
                disabledBorder: defaultBorder,
              ),
            ),
            TextFormField(
              controller: viewModel.jogadorPorTimeController,
              cursorColor: Colors.white,
              keyboardType: TextInputType.number,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
              decoration: const InputDecoration(
                hintText: 'Quatidade de jogadores por time',
                hintStyle: TextStyle(color: Colors.white),
                border: defaultBorder,
                enabledBorder: defaultBorder,
                focusedBorder: defaultBorder,
                errorBorder: defaultBorder,
                disabledBorder: defaultBorder,
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  fixedSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  'SORTEAR',
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(color: Colors.white),
                ),
                onPressed: () async {
                  if (viewModel.jogadorPorTimeController.text.trim().isEmpty) {
                    message.showMessageError(
                      context,
                      'Informe a quantidade de jogadores por time',
                    );
                    return;
                  }
                  final db = context.read<AppDatabase>();
                  final notifier = context.read<FuteRolandoNotifier>();
                  final navigator = Navigator.of(context);
                  await db.clearAll();
                  await viewModel.saveJogadoresPorTime();
                  await viewModel.saveAllNames();
                  await notifier.setFuteRolando(false);
                  viewModel.jogadorPorTimeController.clear();
                  if (!context.mounted) return;
                  for (var i = 0; i <= 5; i++) {
                    viewModel.divideList();
                  }
                  if (!context.mounted) return;
                  navigator.pushReplacement(
                    MaterialPageRoute<void>(
                      builder: (_) => const ListTimePage(),
                    ),
                  );
                },
              ),
            ),
            const AmountPersonsPage(),
          ],
        ),
      ),
    );
  }
}

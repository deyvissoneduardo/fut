import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../auth/auth_notifier.dart';
import '../auth/login_screen.dart';
import '../games/games_screen.dart';
import '../games/selected_game_notifier.dart';
import 'fute_rolando_notifier.dart';
import 'home_page.dart';
import 'page/list_time_page.dart';

class InitialRoute extends StatelessWidget {
  const InitialRoute({super.key});

  @override
  Widget build(BuildContext context) {
    final authNotifier = context.watch<AuthNotifier>();

    if (authNotifier.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (!authNotifier.isAuthenticated) {
      return const LoginScreen();
    }

    final selectedGame = context.watch<SelectedGameNotifier>().selectedGameId;
    if (selectedGame == null) {
      return const GamesScreen();
    }

    final futeRolando = context.watch<FuteRolandoNotifier>().futeRolando;
    return futeRolando ? const HomePage() : const ListTimePage();
  }
}

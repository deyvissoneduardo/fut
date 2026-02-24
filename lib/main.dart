import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/core/logger/app_logger.dart';
import 'app/core/network/dio_rest_client.dart';
import 'app/data/database/app_database.dart';
import 'app/data/repositories/auth_repository_impl.dart';
import 'app/data/repositories/game_repository_impl.dart';
import 'app/data/repositories/shared_prefs_auth_storage.dart';
import 'app/data/repositories/sqflite_all_names_repository.dart';
import 'app/data/repositories/sqflite_config_repository.dart';
import 'app/data/repositories/sqflite_divided_lists_repository.dart';
import 'app/data/repositories/sqflite_fute_rolando_repository.dart';
import 'app/data/repositories/sqflite_history_repository.dart';
import 'app/domain/repositories/all_names_repository.dart';
import 'app/domain/repositories/auth_repository.dart';
import 'app/domain/repositories/auth_storage.dart';
import 'app/domain/repositories/game_repository.dart';
import 'app/domain/repositories/config_repository.dart';
import 'app/domain/repositories/divided_lists_repository.dart';
import 'app/domain/repositories/history_repository.dart';
import 'app/modules/auth/auth_notifier.dart';
import 'app/modules/auth/login_view_model.dart';
import 'app/modules/games/games_view_model.dart';
import 'app/modules/games/selected_game_notifier.dart';
import 'app/modules/home/fute_rolando_notifier.dart';
import 'app/modules/home/home_view_model.dart';
import 'app/modules/home/initial_route.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('pt_BR', null);
  final prefs = await SharedPreferences.getInstance();
  final db = await AppDatabase.getInstance();
  final dividedListsRepo = SqfliteDividedListsRepository(db);
  final allNamesRepo = SqfliteAllNamesRepository(db);
  final historyRepo = SqfliteHistoryRepository(db);
  final configRepo = SqfliteConfigRepository(db);
  final futeRolandoRepo = SqfliteFuteRolandoRepository(db);
  final authStorage = SharedPrefsAuthStorage(prefs);

  final futeRolandoNotifier = FuteRolandoNotifier(futeRolandoRepo);
  await futeRolandoNotifier.load();

  final logger = AppLogger();
  final restClient = DioRestClient(
    baseUrl: 'https://api-futebol-06387567b79a.herokuapp.com/api',
    logger: logger,
    storage: authStorage,
  );
  final authNotifier = AuthNotifier(authStorage, restClient);
  await authNotifier.load();

  runApp(
    MultiProvider(
      providers: [
        Provider<AppDatabase>.value(value: db),
        Provider<AppLogger>.value(value: logger),
        Provider<AuthStorage>.value(value: authStorage),
        Provider<DioRestClient>.value(value: restClient),
        ChangeNotifierProvider<AuthNotifier>.value(value: authNotifier),
        Provider<AuthRepository>.value(
          value: AuthRepositoryImpl(restClient: restClient),
        ),
        Provider<GameRepository>.value(
          value: GameRepositoryImpl(restClient: restClient),
        ),
        ChangeNotifierProvider<SelectedGameNotifier>(
          create: (_) => SelectedGameNotifier(),
        ),
        Provider<DividedListsRepository>.value(value: dividedListsRepo),
        Provider<AllNamesRepository>.value(value: allNamesRepo),
        Provider<HistoryRepository>.value(value: historyRepo),
        Provider<ConfigRepository>.value(value: configRepo),
        ChangeNotifierProvider<FuteRolandoNotifier>.value(
          value: futeRolandoNotifier,
        ),
        ChangeNotifierProvider<LoginViewModel>(
          create: (context) => LoginViewModel(
            context.read<AuthRepository>(),
            context.read<AuthNotifier>(),
          ),
        ),
        ChangeNotifierProvider<GamesViewModel>(
          create: (context) => GamesViewModel(
            context.read<GameRepository>(),
          ),
        ),
        ChangeNotifierProvider<HomeViewModel>(
          create: (context) => HomeViewModel(
            context.read<DividedListsRepository>(),
            context.read<AllNamesRepository>(),
            context.read<HistoryRepository>(),
            context.read<ConfigRepository>(),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Fute Rolando',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.dark(
            brightness: Brightness.dark,
            surface: const Color(0xFF1C1B1F),
            onSurface: const Color(0xFFE6E1E5),
            onSurfaceVariant: const Color(0xFFCAC4D0),
            primary: const Color(0xFFD0BCFF),
            onPrimary: const Color(0xFF381E72),
            secondary: const Color(0xFFCCC2DC),
            onSecondary: const Color(0xFF332D41),
            tertiary: const Color(0xFFEFB8C8),
            outline: const Color(0xFF938F99),
          ),
        ),
        initialRoute: '/',
        routes: {'/': (context) => const InitialRoute()},
        debugShowCheckedModeBanner: false,
      ),
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:appfut/app/core/ui/animated_top_snack_bar.dart';
import 'package:appfut/app/modules/auth/login_screen.dart';
import 'package:appfut/app/modules/auth/login_view_model.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_auth_notifier.dart';

void main() {
  group('LoginScreen', () {
    late FakeAuthRepository fakeAuthRepo;
    late FakeAuthNotifier fakeAuthNotifier;
    late LoginViewModel viewModel;

    setUp(() {
      fakeAuthRepo = FakeAuthRepository();
      fakeAuthNotifier = FakeAuthNotifier();
      viewModel = LoginViewModel(fakeAuthRepo, fakeAuthNotifier);
    });

    tearDown(() {
      viewModel.dispose();
    });

    Widget buildTestWidget() {
      return MaterialApp(
        home: ChangeNotifierProvider<LoginViewModel>.value(
          value: viewModel,
          child: const LoginScreen(),
        ),
      );
    }

    testWidgets('exibe campos de e-mail e senha', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(find.text('E-mail'), findsOneWidget);
      expect(find.text('Senha'), findsOneWidget);
    });

    testWidgets('exibe botão Acessar', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.text('Acessar'), findsOneWidget);
      expect(find.byType(FilledButton), findsOneWidget);
    });

    testWidgets('exibe título Fute Rolando', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.text('Fute Rolando'), findsOneWidget);
      expect(find.text('Entre com sua conta'), findsOneWidget);
    });

    testWidgets('botão acionável quando não está loading', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final button = find.byType(FilledButton);
      expect(tester.widget<FilledButton>(button).onPressed, isNotNull);
    });

    testWidgets('exibe mensagem de erro via snackbar quando há erro',
        (tester) async {
      viewModel.emailController.text = 'a';
      await viewModel.login();
      await tester.pumpWidget(buildTestWidget());
      await tester.pump();
      await tester.pump();

      expect(find.byType(AnimatedTopSnackBar), findsOneWidget);

      await tester.pump(const Duration(seconds: 5));
    });
  });
}

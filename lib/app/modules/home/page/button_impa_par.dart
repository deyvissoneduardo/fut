import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../home_view_model.dart';

class ButtonImpaPar extends StatelessWidget {
  const ButtonImpaPar({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<HomeViewModel>();

    return IconButton(
      icon: const Icon(Icons.numbers, size: 28),
      onPressed: () {
        viewModel.setSortZero();
        viewModel.generateRandomNumber();
        showAdaptiveDialog<void>(
          context: context,
          builder: (ctx) => Consumer<HomeViewModel>(
            builder: (_, vm, _) => AlertDialog(
              title: vm.isLoading
                  ? const SizedBox(
                      height: 56,
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    )
                  : Text(
                      '${vm.sort} é ${vm.sort % 2 == 0 ? 'par' : 'ímpar'}',
                    ),
              actions: [
                FilledButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('OK'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

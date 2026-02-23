import 'package:flutter/material.dart';

class ButtonDelete extends StatelessWidget {
  const ButtonDelete({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () {
        showAdaptiveDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog.adaptive(
            title: const Text('Deletar Lista ?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                style: const ButtonStyle(
                  side: WidgetStatePropertyAll<BorderSide>(
                    BorderSide(color: Colors.redAccent),
                  ),
                ),
                child: const Text(
                  'Cancelar',
                  style: TextStyle(color: Colors.redAccent),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  onPressed();
                },
                child: const Text('Confirmar'),
              ),
            ],
          ),
        );
      },
      icon: const Icon(Icons.delete_forever, color: Colors.red, size: 30),
    );
  }
}

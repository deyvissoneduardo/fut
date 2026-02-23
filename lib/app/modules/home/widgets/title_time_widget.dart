import 'package:flutter/material.dart';

class TitleTimeWidget extends StatelessWidget {
  const TitleTimeWidget({super.key, required this.i});

  final int i;

  String get _label {
    switch (i) {
      case 0:
        return 'Jogando Time 01';
      case 1:
        return 'Jogando Time 02';
      case 2:
        return 'Primeira';
      case 3:
        return 'Segunda';
      case 4:
        return 'Terceira';
      case 5:
        return 'Quarta';
      case 6:
        return 'Quinta';
      default:
        return 'Time ${i + 1}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      _label,
      style: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
        fontSize: 20,
        color: theme.colorScheme.onSurface,
      ),
    );
  }
}

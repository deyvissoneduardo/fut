import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/exceptions/repository_exception.dart';
import '../../../core/helpers/snackbar_service.dart';
import '../../../domain/models/game/create_game_request.dart';
import '../games_view_model.dart';

class CreateGameDialog extends StatefulWidget {
  const CreateGameDialog({super.key});

  @override
  State<CreateGameDialog> createState() => _CreateGameDialogState();
}

class _CreateGameDialogState extends State<CreateGameDialog> {
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  bool get _canCreate => _selectedDate != null && _selectedTime != null;

  @override
  Widget build(BuildContext context) {
    final dateStr = _selectedDate != null
        ? DateFormat('dd/MM/yyyy').format(_selectedDate!)
        : 'Selecione a data';
    final timeStr = _selectedTime != null
        ? '${_selectedTime!.hour.toString().padLeft(2, '0')}:'
            '${_selectedTime!.minute.toString().padLeft(2, '0')}'
        : 'Selecione a hora';

    return AlertDialog(
      title: const Text('Novo jogo'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OutlinedButton.icon(
            onPressed: () => _pickDate(context),
            icon: const Icon(Icons.calendar_today),
            label: Text(dateStr),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => _pickTime(context),
            icon: const Icon(Icons.access_time),
            label: Text(timeStr),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _canCreate ? () => _createGame(context) : null,
          child: const Text('Criar'),
        ),
      ],
    );
  }

  Future<void> _pickDate(BuildContext context) async {
    final now = DateTime.now();
    final firstDate = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? firstDate,
      firstDate: firstDate,
      lastDate: firstDate.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _createGame(BuildContext context) async {
    if (_selectedDate == null || _selectedTime == null) return;

    final startDate = DateFormat('yyyy-MM-dd').format(_selectedDate!);
    final startHour =
        '${_selectedTime!.hour.toString().padLeft(2, '0')}:'
        '${_selectedTime!.minute.toString().padLeft(2, '0')}';

    final request = CreateGameRequest(
      startDate: startDate,
      startHour: startHour,
    );

    final viewModel = context.read<GamesViewModel>();
    final result = await viewModel.createGame(request);

    if (!context.mounted) return;

    result.when(
      onSuccess: (_) {
        Navigator.of(context).pop(true);
      },
      onFailure: (RepositoryException e) {
        TopSnackBarService().showMessageError(context, e.message);
      },
    );
  }
}

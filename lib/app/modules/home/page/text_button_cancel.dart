// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';

class TextButtonCancel extends StatelessWidget {
  final VoidCallback onPressed;
  const TextButtonCancel({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return TextButton(onPressed: onPressed, child: const Text('Cancelar'));
  }
}

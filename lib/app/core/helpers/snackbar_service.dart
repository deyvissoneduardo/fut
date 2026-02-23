import 'package:flutter/material.dart';

import '../ui/animated_top_snack_bar.dart';

abstract class SnackBarService {
  void showMessageError(BuildContext context, String text);
  void showMessageSuccess(BuildContext context, String text);
  void showMessageInfo(BuildContext context, String text);
}

class TopSnackBarService extends SnackBarService {
  static const _duration = Duration(seconds: 4);

  @override
  void showMessageError(BuildContext context, String text) {
    _showTopSnackBar(
      context,
      text,
      backgroundColor: Colors.red,
      icon: Icons.error_outline,
    );
  }

  @override
  void showMessageSuccess(BuildContext context, String text) {
    _showTopSnackBar(
      context,
      text,
      backgroundColor: Colors.green,
      icon: Icons.check_circle_outline,
    );
  }

  @override
  void showMessageInfo(BuildContext context, String text) {
    _showTopSnackBar(
      context,
      text,
      backgroundColor: Colors.grey,
      icon: Icons.info_outline,
    );
  }

  void _showTopSnackBar(
    BuildContext context,
    String text, {
    required Color backgroundColor,
    required IconData icon,
  }) {
    final overlay = Overlay.of(context);
    late OverlayEntry overlayEntry;

    overlayEntry = OverlayEntry(
      builder: (context) => AnimatedTopSnackBar(
        text: text,
        backgroundColor: backgroundColor,
        icon: icon,
        onDismiss: () => overlayEntry.remove(),
      ),
    );

    overlay.insert(overlayEntry);

    Future.delayed(_duration, () {
      if (overlayEntry.mounted) {
        overlayEntry.remove();
      }
    });
  }
}

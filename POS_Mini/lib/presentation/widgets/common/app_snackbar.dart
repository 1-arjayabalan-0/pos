import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';

enum SnackbarType { success, error, info }

/// Shows messages from anywhere (no BuildContext needed), because
/// [messengerKey] is attached to MaterialApp in app.dart.
///
/// ```dart
/// AppSnackbar.error(failure.message);
/// AppSnackbar.success('Order saved');
/// ```
abstract final class AppSnackbar {
  static final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  static void success(String message) => show(message, type: SnackbarType.success);
  static void error(String message) => show(message, type: SnackbarType.error);
  static void info(String message) => show(message, type: SnackbarType.info);

  static void show(String message, {SnackbarType type = SnackbarType.info}) {
    final messenger = messengerKey.currentState;
    if (messenger == null) return;

    final (color, icon) = switch (type) {
      SnackbarType.success => (AppColors.success, Icons.check_circle_outline_rounded),
      SnackbarType.error => (const Color(0xFFD32F2F), Icons.error_outline_rounded),
      SnackbarType.info => (AppColors.info, Icons.info_outline_rounded),
    };

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: color,
          content: Row(
            children: [
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(message, style: const TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      );
  }
}

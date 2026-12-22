import 'package:material_ui/material_ui.dart';

import '../../../core/utils/extensions.dart';

/// Centered loading indicator with an optional message.
class AppLoader extends StatelessWidget {
  const AppLoader({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          if (message != null) ...[
            SizedBox(height: context.dimens.md),
            Text(message!, style: context.textTheme.bodyMedium),
          ],
        ],
      ),
    );
  }
}

/// Dims the screen and blocks taps while [isLoading] (e.g. while saving).
class AppLoadingOverlay extends StatelessWidget {
  const AppLoadingOverlay({super.key, required this.isLoading, required this.child});

  final bool isLoading;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading)
          Positioned.fill(
            child: ColoredBox(
              color: Colors.black.withValues(alpha: 0.25),
              child: const AppLoader(),
            ),
          ),
      ],
    );
  }
}

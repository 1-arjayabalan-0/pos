import 'package:material_ui/material_ui.dart';

import '../../../core/utils/extensions.dart';

/// Semi-transparent card that holds the form, on top of the background.
class LoginCard extends StatelessWidget {
  const LoginCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dimens = context.dimens;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surface.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(dimens.radius * 1.6),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(dimens.xl),
        child: child,
      ),
    );
  }
}

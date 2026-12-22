import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/utils/extensions.dart';

/// App logo + two-tone app name + tagline, shown above the login card.
class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final dimens = context.dimens;
    final textTheme = context.textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: EdgeInsets.all(dimens.md),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.15),
            border: Border.all(color: Colors.white.withValues(alpha: 0.4), width: 1.5),
          ),
          child: Icon(
            Icons.point_of_sale_rounded,
            size: dimens.iconSize * 2.2,
            color: Colors.white,
          ),
        ),
        SizedBox(height: dimens.md),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: AppStrings.brandFirst,
                style: textTheme.displaySmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                ),
              ),
              TextSpan(
                text: ' ${AppStrings.brandSecond}',
                style: textTheme.displaySmall?.copyWith(
                  color: const Color(0xFF7FE7F2),
                  fontWeight: FontWeight.w300,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: dimens.xs),
        Text(
          AppStrings.brandTagline,
          textAlign: TextAlign.center,
          style: textTheme.bodyMedium?.copyWith(
            color: Colors.white.withValues(alpha: 0.85),
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

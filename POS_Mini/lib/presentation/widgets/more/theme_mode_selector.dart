import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/theme_cubit.dart';
import '../../../core/utils/extensions.dart';

/// System / Light / Dark choice. "System" (default) follows the phone's
/// dark-mode setting automatically.
class ThemeModeSelector extends StatelessWidget {
  const ThemeModeSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final mode = context.watch<ThemeCubit>().state;
    final dimens = context.dimens;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: dimens.lg, vertical: dimens.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.palette_outlined, color: context.colors.onSurface),
              SizedBox(width: dimens.md + 4),
              Text(AppStrings.theme, style: context.textTheme.bodyLarge),
            ],
          ),
          SizedBox(height: dimens.sm),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: Icon(Icons.brightness_auto_outlined),
                  label: Text(AppStrings.themeSystem),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: Icon(Icons.light_mode_outlined),
                  label: Text(AppStrings.themeLight),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: Icon(Icons.dark_mode_outlined),
                  label: Text(AppStrings.themeDark),
                ),
              ],
              selected: {mode},
              onSelectionChanged: (selection) =>
                  context.read<ThemeCubit>().setThemeMode(selection.first),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../bottom_nav/bottom_bar_space.dart';

/// Extended add button for screens inside the bottom-bar shell.
///
/// A normal FAB would sit behind our bottom bar, so this one is lifted by
/// the bar's height ([BottomBarSpace]). Outside the shell the lift is 0,
/// so it's safe to use on any screen.
class BarAwareFab extends StatelessWidget {
  const BarAwareFab({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon = Icons.add_rounded,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: BottomBarSpace.of(context)),
      child: FloatingActionButton.extended(
        heroTag: null,
        icon: Icon(icon),
        label: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Text(label, key: ValueKey(label)),
        ),
        onPressed: onPressed,
      ),
    );
  }
}

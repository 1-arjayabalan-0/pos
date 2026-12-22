import 'package:material_ui/material_ui.dart';

/// Tells widgets inside the shell how tall the bottom bar is, so things
/// like floating buttons can sit above it. 0 outside the shell.
///
/// Needed because Scaffold strips MediaQuery padding before building its
/// floating action button.
class BottomBarSpace extends InheritedWidget {
  const BottomBarSpace({super.key, required this.height, required super.child});

  final double height;

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BottomBarSpace>()?.height ?? 0;

  @override
  bool updateShouldNotify(BottomBarSpace oldWidget) => height != oldWidget.height;
}

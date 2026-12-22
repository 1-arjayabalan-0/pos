import 'package:material_ui/material_ui.dart';

/// Animates the content when switching between section tabs
/// (fade + small slide). Give each section's content a different [sectionId].
class SectionSwitcher extends StatelessWidget {
  const SectionSwitcher({super.key, required this.sectionId, required this.child});

  final String sectionId;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween(begin: const Offset(0.04, 0), end: Offset.zero).animate(animation),
          child: child,
        ),
      ),
      child: KeyedSubtree(key: ValueKey(sectionId), child: child),
    );
  }
}

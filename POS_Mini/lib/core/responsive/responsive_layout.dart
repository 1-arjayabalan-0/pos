import 'package:material_ui/material_ui.dart';

import 'breakpoints.dart';

/// Shows a different layout per screen size, based on the space this widget
/// actually gets (works inside split views / side panels too).
///
/// Only the matching builder runs, so unused layouts cost nothing.
///
/// ```dart
/// ResponsiveLayout(
///   mobile: (_) => const ProductsMobileView(),
///   tablet: (_) => const ProductsWithCartPanel(),
/// )
/// ```
class ResponsiveLayout extends StatelessWidget {
  const ResponsiveLayout({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  });

  final WidgetBuilder mobile;

  /// Falls back to [mobile].
  final WidgetBuilder? tablet;

  /// Falls back to [tablet], then [mobile].
  final WidgetBuilder? desktop;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final builder = switch (Breakpoints.fromWidth(constraints.maxWidth)) {
          DeviceType.mobile => mobile,
          DeviceType.tablet => tablet ?? mobile,
          DeviceType.desktop => desktop ?? tablet ?? mobile,
        };
        return builder(context);
      },
    );
  }
}

/// Same idea, but gives you the [DeviceType] to tweak a single layout.
class ResponsiveBuilder extends StatelessWidget {
  const ResponsiveBuilder({super.key, required this.builder});

  final Widget Function(BuildContext context, DeviceType deviceType) builder;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) =>
          builder(context, Breakpoints.fromWidth(constraints.maxWidth)),
    );
  }
}

/// Centers content and caps its width on large screens.
class MaxWidthContainer extends StatelessWidget {
  const MaxWidthContainer({
    super.key,
    required this.child,
    this.maxWidth = Breakpoints.maxContentWidth,
    this.alignment = Alignment.topCenter,
  });

  final Widget child;
  final double maxWidth;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

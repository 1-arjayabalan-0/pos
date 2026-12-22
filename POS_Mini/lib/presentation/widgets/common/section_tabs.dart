import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_modules.dart';
import '../../../core/utils/extensions.dart';

/// Category tabs at the top of Master / Katha / Stock.
///
/// The selected section comes from the route; when it changes, the pill
/// indicator slides to the new tab. Scrollable, so long labels fit phones.
class SectionTabs extends StatefulWidget implements PreferredSizeWidget {
  const SectionTabs({
    super.key,
    required this.sections,
    required this.selected,
    required this.onSelected,
  });

  final List<ModuleSection> sections;
  final ModuleSection selected;
  final ValueChanged<ModuleSection> onSelected;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  State<SectionTabs> createState() => _SectionTabsState();
}

class _SectionTabsState extends State<SectionTabs> with SingleTickerProviderStateMixin {
  late final TabController _controller = TabController(
    length: widget.sections.length,
    initialIndex: _indexOf(widget.selected),
    vsync: this,
  );

  int _indexOf(ModuleSection s) {
    final i = widget.sections.indexWhere((e) => e.id == s.id);
    return i < 0 ? 0 : i;
  }

  @override
  void didUpdateWidget(SectionTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    final index = _indexOf(widget.selected);
    if (index != _controller.index) _controller.animateTo(index);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;

    return SizedBox(
      height: widget.preferredSize.height,
      child: TabBar(
        controller: _controller,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        padding: EdgeInsets.symmetric(horizontal: dimens.sm),
        labelPadding: EdgeInsets.symmetric(horizontal: dimens.xs),
        dividerColor: Colors.transparent,
        splashBorderRadius: BorderRadius.circular(24),
        indicatorSize: TabBarIndicatorSize.tab,
        indicatorPadding: const EdgeInsets.symmetric(vertical: 8),
        indicator: BoxDecoration(
          color: colors.primary,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: colors.primary.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        labelColor: colors.onPrimary,
        unselectedLabelColor: colors.onSurfaceVariant,
        labelStyle: context.textTheme.labelLarge,
        unselectedLabelStyle: context.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w500),
        onTap: (index) => widget.onSelected(widget.sections[index]),
        tabs: [
          for (final section in widget.sections)
            Tab(
              height: 40,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(section.icon, size: 18),
                    const SizedBox(width: 6),
                    Text(section.label),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

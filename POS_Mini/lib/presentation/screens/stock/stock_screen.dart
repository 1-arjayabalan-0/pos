import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_modules.dart';
import '../../widgets/common/bar_aware_fab.dart';
import '../../widgets/common/empty_view.dart';
import '../../widgets/common/section_switcher.dart';
import '../../widgets/common/section_tabs.dart';

/// Stock view screen (/stock/<section>) with category tabs on top.
/// Opened from the Dashboard bar; shows Bar B. The add button opens
/// /stock/<section>/create -> bottom bar hidden.
class StockScreen extends StatelessWidget {
  const StockScreen({super.key, required this.section});

  static const AppModule module = AppModules.stock;

  final ModuleSection section;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(module.title),
        bottom: SectionTabs(
          sections: module.sections,
          selected: section,
          onSelected: (s) => context.go(module.sectionPath(s)),
        ),
      ),
      // Replace each EmptyView with that section's list when you build it.
      body: SectionSwitcher(
        sectionId: section.id,
        child: EmptyView(
          icon: section.icon,
          title: 'Nothing in ${section.label.toLowerCase()} yet',
          message: 'Tap "${section.createLabel}" to record stock.',
        ),
      ),
      floatingActionButton: BarAwareFab(
        label: section.createLabel,
        onPressed: () => context.push(module.createPath(section)),
      ),
    );
  }
}

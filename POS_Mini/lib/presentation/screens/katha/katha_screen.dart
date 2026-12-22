import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_modules.dart';
import '../../widgets/common/bar_aware_fab.dart';
import '../../widgets/common/empty_view.dart';
import '../../widgets/common/section_switcher.dart';
import '../../widgets/common/section_tabs.dart';

/// Katha view screen (/katha/<section>) with category tabs on top.
/// View screen -> bottom bar shown. The add button opens
/// /katha/<section>/create -> bottom bar hidden.
class KathaScreen extends StatelessWidget {
  const KathaScreen({super.key, required this.section});

  static const AppModule module = AppModules.katha;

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
          title: 'No ${section.label.toLowerCase()} entries yet',
          message: 'Tap "${section.createLabel}" to add the first one.',
        ),
      ),
      floatingActionButton: BarAwareFab(
        label: section.createLabel,
        onPressed: () => context.push(module.createPath(section)),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_modules.dart';
import '../../widgets/common/empty_view.dart';

/// Placeholder create screen for any module section
/// (/master/items/create, /katha/customers/create, /stock/in/create ...).
/// Outside the shell: no bottom bar, full space for the form.
///
/// When you build a real form, give that section its own screen and point
/// its 'create' route to it in app_router.dart.
class SectionCreateScreen extends StatelessWidget {
  const SectionCreateScreen({super.key, required this.module, required this.section});

  final AppModule module;
  final ModuleSection section;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(section.createLabel)),
      body: EmptyView(
        icon: section.icon,
        title: '${module.title} - ${section.label}',
        message: 'The form is coming soon.',
      ),
    );
  }
}

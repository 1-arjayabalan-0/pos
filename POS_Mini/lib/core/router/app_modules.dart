import 'package:material_ui/material_ui.dart';

import '../constants/app_strings.dart';
import 'route_names.dart';

/// One tab inside a module (e.g. "Customers" inside Master).
class ModuleSection {
  const ModuleSection({
    required this.id,
    required this.label,
    required this.icon,
    required this.createLabel,
  });

  /// URL part: `/master/<id>`
  final String id;
  final String label;
  final IconData icon;

  /// Text on the add button, e.g. "Add Customer".
  final String createLabel;
}

/// A bottom-bar module with category tabs on top.
///
/// Routes are generated from this:
/// - `/<module>`                  -> first section
/// - `/<module>/<section>`        -> view screen (bottom bar shown)
/// - `/<module>/<section>/create` -> create screen (bottom bar hidden)
class AppModule {
  const AppModule({
    required this.title,
    required this.basePath,
    required this.sections,
  });

  final String title;
  final String basePath;
  final List<ModuleSection> sections;

  ModuleSection get firstSection => sections.first;

  /// Finds a section by id; unknown ids fall back to the first section.
  ModuleSection section(String? id) =>
      sections.firstWhere((s) => s.id == id, orElse: () => firstSection);

  String sectionPath(ModuleSection s) => '$basePath/${s.id}';
  String createPath(ModuleSection s) => '$basePath/${s.id}/create';
}

/// Rename, add or re-order sections here: tabs and routes follow.
abstract final class AppModules {
  static const AppModule master = AppModule(
    title: AppStrings.master,
    basePath: RoutePaths.master,
    sections: [
      ModuleSection(id: 'items', label: 'Items', icon: Icons.shopping_bag_outlined, createLabel: 'Add Item'),
      ModuleSection(id: 'categories', label: 'Categories', icon: Icons.category_outlined, createLabel: 'Add Category'),
      ModuleSection(id: 'customers', label: 'Customers', icon: Icons.people_alt_outlined, createLabel: 'Add Customer'),
      ModuleSection(id: 'suppliers', label: 'Suppliers', icon: Icons.local_shipping_outlined, createLabel: 'Add Supplier'),
    ],
  );

  static const AppModule katha = AppModule(
    title: AppStrings.katha,
    basePath: RoutePaths.katha,
    sections: [
      ModuleSection(id: 'customers', label: 'Customer Katha', icon: Icons.person_outline_rounded, createLabel: 'New Entry'),
      ModuleSection(id: 'suppliers', label: 'Supplier Katha', icon: Icons.storefront_outlined, createLabel: 'New Entry'),
      ModuleSection(id: 'transactions', label: 'Transactions', icon: Icons.swap_horiz_rounded, createLabel: 'Add Transaction'),
    ],
  );

  static const AppModule stock = AppModule(
    title: AppStrings.stock,
    basePath: RoutePaths.stock,
    sections: [
      ModuleSection(id: 'all', label: 'All Stock', icon: Icons.inventory_outlined, createLabel: 'Add Stock'),
      ModuleSection(id: 'low', label: 'Low Stock', icon: Icons.warning_amber_rounded, createLabel: 'Add Stock'),
      ModuleSection(id: 'in', label: 'Stock In', icon: Icons.move_to_inbox_outlined, createLabel: 'Stock In'),
      ModuleSection(id: 'out', label: 'Stock Out', icon: Icons.outbox_outlined, createLabel: 'Stock Out'),
    ],
  );
}

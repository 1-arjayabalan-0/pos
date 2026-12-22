import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/router/app_modules.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/extensions.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../widgets/common/fade_slide_in.dart';
import '../../widgets/dashboard/dashboard_empty_card.dart';
import '../../widgets/dashboard/dashboard_header.dart';
import '../../widgets/dashboard/dashboard_quick_action.dart';
import '../../widgets/dashboard/dashboard_section_title.dart';
import '../../widgets/dashboard/dashboard_stat_card.dart';

/// First screen after login (Bar A).
///
/// Summary numbers show 0 until a DashboardBloc loads real data.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  static const Duration _step = Duration(milliseconds: 70);

  @override
  Widget build(BuildContext context) {
    final userName = context.select((AuthBloc bloc) => bloc.state.user?.name ?? '');
    final dimens = context.dimens;
    final padding = MediaQuery.paddingOf(context); // includes the bottom bar
    final master = AppModules.master;
    final stock = AppModules.stock;

    return Scaffold(
      body: MaxWidthContainer(
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            dimens.lg,
            padding.top + dimens.md,
            dimens.lg,
            padding.bottom + dimens.xl,
          ),
          children: [
            FadeSlideIn(child: DashboardHeader(userName: userName)),
            SizedBox(height: dimens.xl),

            // Today's summary
            const FadeSlideIn(
              delay: _step,
              child: DashboardSectionTitle(title: "Today's Summary"),
            ),
            SizedBox(height: dimens.sm),
            FadeSlideIn(
              delay: _step * 2,
              child: GridView.count(
                crossAxisCount: context.responsive(mobile: 2, tablet: 4),
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                mainAxisSpacing: dimens.md,
                crossAxisSpacing: dimens.md,
                childAspectRatio: context.responsive(mobile: 1.45, tablet: 1.6, desktop: 1.9),
                children: [
                  DashboardStatCard(
                    label: "Today's Sales",
                    value: 0.toCurrency(),
                    icon: Icons.trending_up_rounded,
                    color: AppColors.success,
                  ),
                  const DashboardStatCard(
                    label: 'Bills Today',
                    value: '0',
                    icon: Icons.receipt_long_rounded,
                    color: AppColors.info,
                  ),
                  DashboardStatCard(
                    label: 'Katha Due',
                    value: 0.toCurrency(),
                    icon: Icons.menu_book_rounded,
                    color: AppColors.warning,
                    onTap: () => context.go(RoutePaths.katha),
                  ),
                  DashboardStatCard(
                    label: 'Low Stock',
                    value: '0',
                    icon: Icons.warning_amber_rounded,
                    color: context.colors.error,
                    onTap: () => context.go(stock.sectionPath(stock.section('low'))),
                  ),
                ],
              ),
            ),
            SizedBox(height: dimens.xl),

            // Quick actions (create screens: no bottom bar)
            FadeSlideIn(
              delay: _step * 3,
              child: const DashboardSectionTitle(title: 'Quick Actions'),
            ),
            SizedBox(height: dimens.sm),
            FadeSlideIn(
              delay: _step * 4,
              child: Row(
                children: [
                  Expanded(
                    child: DashboardQuickAction(
                      label: AppStrings.createBill,
                      icon: Icons.point_of_sale_rounded,
                      color: context.colors.primary,
                      onTap: () => context.push(RoutePaths.createBill),
                    ),
                  ),
                  Expanded(
                    child: DashboardQuickAction(
                      label: 'Add Item',
                      icon: Icons.add_box_outlined,
                      color: AppColors.success,
                      onTap: () => context.push(master.createPath(master.section('items'))),
                    ),
                  ),
                  Expanded(
                    child: DashboardQuickAction(
                      label: 'Add Customer',
                      icon: Icons.person_add_alt_1_outlined,
                      color: AppColors.info,
                      onTap: () => context.push(master.createPath(master.section('customers'))),
                    ),
                  ),
                  Expanded(
                    child: DashboardQuickAction(
                      label: 'Stock In',
                      icon: Icons.move_to_inbox_outlined,
                      color: AppColors.warning,
                      onTap: () => context.push(stock.createPath(stock.section('in'))),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: dimens.xl),

            // Recent bills
            FadeSlideIn(
              delay: _step * 5,
              child: const DashboardSectionTitle(title: 'Recent Bills'),
            ),
            SizedBox(height: dimens.sm),
            FadeSlideIn(
              delay: _step * 6,
              child: const DashboardEmptyCard(
                icon: Icons.receipt_long_outlined,
                message: 'No bills yet today. Tap + to create your first bill.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

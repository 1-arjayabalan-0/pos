import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../widgets/common/empty_view.dart';

/// Opened by the (+) button. Outside the shell: no bottom bar.
/// Put its widgets in `widgets/bill/`.
class CreateBillScreen extends StatelessWidget {
  const CreateBillScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.createBill)),
      body: const EmptyView(
        icon: Icons.receipt_long_outlined,
        message: 'Billing is coming soon.',
      ),
    );
  }
}

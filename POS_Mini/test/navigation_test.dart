import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' show Right, Unit, unit;
import 'package:material_ui/material_ui.dart';
import 'package:pos_mini/core/responsive/breakpoints.dart';
import 'package:pos_mini/core/router/app_router.dart';
import 'package:pos_mini/core/storage/session_manager.dart';
import 'package:pos_mini/core/theme/app_theme.dart';
import 'package:pos_mini/core/utils/typedefs.dart';
import 'package:pos_mini/domain/entities/user.dart';
import 'package:pos_mini/domain/repositories/auth_repository.dart';
import 'package:pos_mini/domain/usecases/auth/get_current_user_usecase.dart';
import 'package:pos_mini/domain/usecases/auth/logout_usecase.dart';
import 'package:pos_mini/presentation/blocs/auth/auth_bloc.dart';
import 'package:pos_mini/presentation/widgets/bottom_nav/app_bottom_nav_bar.dart';
import 'package:pos_mini/presentation/widgets/bottom_nav/create_bill_button.dart';

class _LoggedInRepo implements AuthRepository {
  @override
  ResultFuture<User?> getCurrentUser() async =>
      const Right(User(id: '1', name: 'Ravi', mobile: '9876543210'));
  @override
  ResultFuture<User> login({required String mobile, required String pin}) =>
      throw UnimplementedError();
  @override
  ResultFuture<Unit> logout() async => const Right(unit);
}

void main() {
  late AuthBloc authBloc;
  late AppRouter appRouter;

  Finder bar() => find.byType(AppBottomNavBar);
  Finder inBar(String label) => find.descendant(of: bar(), matching: find.text(label));
  // Top-most route, including screens opened with push().
  String location() => appRouter.router.state.matchedLocation;

  Future<void> pumpApp(WidgetTester tester) async {
    final repo = _LoggedInRepo();
    authBloc = AuthBloc(
      getCurrentUser: GetCurrentUserUseCase(repo),
      logout: LogoutUseCase(repo),
      sessionManager: SessionManager(),
    )..add(const AuthStatusChecked());
    appRouter = AppRouter(authBloc);
    await tester.pumpWidget(
      BlocProvider.value(
        value: authBloc,
        child: MaterialApp.router(
          theme: AppTheme.light(DeviceType.mobile),
          routerConfig: appRouter.router,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('after login: Dashboard with Bar A', (tester) async {
    await pumpApp(tester);

    expect(location(), '/dashboard');
    for (final label in ['Master', 'Katha', 'Stock', 'More']) {
      expect(inBar(label), findsOneWidget, reason: label);
    }
    expect(inBar('Dashboard'), findsNothing);
  });

  testWidgets('Stock from Dashboard shows Bar B; Dashboard brings Bar A back', (tester) async {
    await pumpApp(tester);

    await tester.tap(inBar('Stock'));
    await tester.pumpAndSettle();
    expect(location(), '/stock/all');
    for (final label in ['Dashboard', 'Master', 'Katha', 'More']) {
      expect(inBar(label), findsOneWidget, reason: label);
    }
    expect(inBar('Stock'), findsNothing);

    await tester.tap(inBar('Dashboard'));
    await tester.pumpAndSettle();
    expect(location(), '/dashboard');
    expect(inBar('Stock'), findsOneWidget);
  });

  testWidgets('Master: sections keep the bar, create screen hides it', (tester) async {
    await pumpApp(tester);

    await tester.tap(inBar('Master'));
    await tester.pumpAndSettle();
    expect(location(), '/master/items');
    expect(bar(), findsOneWidget);

    await tester.tap(find.text('Customers'));
    await tester.pumpAndSettle();
    expect(location(), '/master/customers');
    expect(bar(), findsOneWidget);

    await tester.tap(find.text('Add Customer'));
    await tester.pumpAndSettle();
    expect(location(), '/master/customers/create');
    expect(bar(), findsNothing);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(location(), '/master/customers');
    expect(bar(), findsOneWidget);
  });

  testWidgets('Katha and Stock: sections keep the bar, create hides it', (tester) async {
    await pumpApp(tester);

    await tester.tap(inBar('Katha'));
    await tester.pumpAndSettle();
    expect(location(), '/katha/customers');
    await tester.tap(find.text('Supplier Katha'));
    await tester.pumpAndSettle();
    expect(location(), '/katha/suppliers');
    expect(bar(), findsOneWidget);
    await tester.tap(find.text('New Entry'));
    await tester.pumpAndSettle();
    expect(location(), '/katha/suppliers/create');
    expect(bar(), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(inBar('Dashboard'));
    await tester.pumpAndSettle();
    await tester.tap(inBar('Stock'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Low Stock'));
    await tester.pumpAndSettle();
    expect(location(), '/stock/low');
    expect(bar(), findsOneWidget);
  });

  testWidgets('(+) opens Create Bill without the bar', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byType(CreateBillButton));
    await tester.pumpAndSettle();
    expect(location(), '/bill/create');
    expect(bar(), findsNothing);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(location(), '/dashboard');
    expect(bar(), findsOneWidget);
  });
}

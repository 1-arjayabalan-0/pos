import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pos_mini/core/constants/app_strings.dart';
import 'package:pos_mini/core/responsive/breakpoints.dart';
import 'package:pos_mini/core/theme/app_theme.dart';
import 'package:pos_mini/presentation/screens/splash/splash_screen.dart';

void main() {
  testWidgets('Splash screen shows the app name', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(DeviceType.mobile),
        home: const SplashScreen(),
      ),
    );

    expect(find.text(AppStrings.appName), findsOneWidget);
  });

  test('Breakpoints map widths to device types', () {
    expect(Breakpoints.fromWidth(390), DeviceType.mobile);
    expect(Breakpoints.fromWidth(800), DeviceType.tablet);
    expect(Breakpoints.fromWidth(1280), DeviceType.desktop);
  });
}

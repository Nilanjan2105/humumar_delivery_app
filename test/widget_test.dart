import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:humumar_delivery/main.dart';

void main() {
  testWidgets(
      'Full Delivery Partner flow: Login -> Profile -> 3-step Registration',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const ProviderScope(
        child: HumumarDeliveryApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Screen 1: Login (no bottom nav bar)
    expect(find.text('HUMUMAR'), findsOneWidget);
    expect(find.text('DELIVERY PARTNER'), findsOneWidget);
    expect(find.text('Welcome Back!'), findsOneWidget);
    expect(find.text('Continue with OTP'), findsOneWidget);
    expect(find.text('Earnings'), findsNothing);

    // Fill demo credentials and log in to Screen 3: Delivery Partner Profile
    await tester.tap(find.text('Demo rider: 9876543210 / 12345678'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(find.text('Delivery Partner Profile'), findsOneWidget);
    expect(find.text('Nilanjan Paul'), findsOneWidget);
    expect(find.text('Verified Partner'), findsNWidgets(2));
    expect(find.text('Online'), findsOneWidget);
    expect(find.text('142'), findsOneWidget);
    expect(find.text('4.8'), findsOneWidget);
    expect(find.text('₹4,250'), findsOneWidget);

    // Toggle Online -> Offline
    await tester.tap(find.text('Online'));
    await tester.pumpAndSettle();
    expect(find.text('Offline'), findsOneWidget);

    // Verify 4-tab bottom navigation labels
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Orders'), findsOneWidget);
    expect(find.text('Earnings'), findsWidgets);
    expect(find.text('Profile'), findsOneWidget);

    // Scroll to Logout and confirm dialog
    await tester.drag(
      find.byType(SingleChildScrollView).last,
      const Offset(0, -450),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();
    expect(find.text('Are you sure you want to log out?'), findsOneWidget);
    await tester.tap(find.widgetWithText(ElevatedButton, 'Logout'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back!'), findsOneWidget);

    // Navigate to Screen 2: Create Account (3-step flow)
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -450),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Create Account'));
    await tester.pumpAndSettle();

    expect(find.text('Create Account'), findsOneWidget);
    expect(find.text('Personal'), findsOneWidget);
    expect(find.text('Vehicle'), findsOneWidget);
    expect(find.text('Documents'), findsOneWidget);

    // Step 1: Personal
    await tester.enterText(
      find.widgetWithText(TextFormField, 'e.g. Nilanjan Paul'),
      'Arjun Sen',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, '98765 43210'),
      '9876509876',
    );
    // Select Date of Birth via DatePicker
    await tester.tap(find.widgetWithText(TextFormField, 'DD MMM YYYY'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'e.g. Kolkata, West Bengal'),
      'Howrah, West Bengal',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Min. 8 characters'),
      'riderpass99',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Re-enter password'),
      'riderpass99',
    );

    await tester.ensureVisible(find.widgetWithText(ElevatedButton, 'Continue'));
    await tester.tap(find.widgetWithText(ElevatedButton, 'Continue'));
    await tester.pumpAndSettle();

    // Step 2: Vehicle
    expect(find.textContaining('Vehicle Registration Number'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'e.g. WB 06 AB 4829'),
      'WB 12 CD 9012',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'e.g. WB06-20190048192'),
      'WB12-20200019283',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'e.g. Honda Activa 6G / Hero Splendor'),
      'TVS Jupiter',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'e.g. Red / Matte Black'),
      'Crimson Red',
    );

    await tester.ensureVisible(find.widgetWithText(ElevatedButton, 'Continue'));
    await tester.tap(find.widgetWithText(ElevatedButton, 'Continue'));
    await tester.pumpAndSettle();

    // Step 3: Documents
    expect(find.text('Profile Photograph'), findsOneWidget);
    expect(find.text('Vehicle Insurance'), findsOneWidget);
  });
}

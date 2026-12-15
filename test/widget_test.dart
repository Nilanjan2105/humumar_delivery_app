import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:humumar_delivery/main.dart';

void main() {
  testWidgets(
      'Full Delivery Partner flow: Login -> Home -> Active Delivery -> Orders -> Earnings -> Profile -> Registration',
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

    // 1. Login Screen (no bottom nav)
    expect(find.text('HUMUMAR'), findsOneWidget);
    expect(find.text('Welcome Back!'), findsOneWidget);
    expect(find.text('Earnings'), findsNothing);

    await tester.tap(find.text('Demo rider: 9876543210 / 12345678'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    // 2. Rider Home Dashboard
    expect(find.text('You are Online'), findsOneWidget);
    expect(find.text('NEW ORDER REQUEST'), findsOneWidget);
    expect(find.text('Daily Delivery Target'), findsOneWidget);

    // Accept incoming order -> Active Delivery screen
    await tester.ensureVisible(find.text('Accept Order'));
    await tester.tap(find.text('Accept Order'));
    await tester.pumpAndSettle();

    expect(find.text('#HM-2026-2041'), findsOneWidget);
    expect(find.text('Navigate'), findsOneWidget);

    // Return back from Active Delivery to Home
    await tester.pageBack();
    await tester.pumpAndSettle();

    // 3. Switch to Orders Tab
    await tester.tap(find.text('Orders'));
    await tester.pumpAndSettle();
    expect(find.text('Orders Management'), findsOneWidget);
    expect(find.textContaining('Active'), findsOneWidget);

    // 4. Switch to Earnings Tab
    await tester.tap(find.text('Earnings'));
    await tester.pumpAndSettle();
    expect(find.text('Earnings & Wallet'), findsOneWidget);
    expect(find.text('Earnings Breakdown'), findsOneWidget);
    expect(find.text('Withdraw'), findsOneWidget);

    // 5. Switch to Profile Tab
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Delivery Partner Profile'), findsOneWidget);
    expect(find.text('Nilanjan Paul'), findsOneWidget);
    expect(find.text('Verified Partner'), findsNWidgets(2));
    expect(find.text('Online'), findsOneWidget);

    // Toggle Online -> Offline
    await tester.tap(find.text('Online'));
    await tester.pumpAndSettle();
    expect(find.text('Offline'), findsOneWidget);

    // Logout back to Login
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

    // 6. Navigate to Create Account (3-step flow)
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

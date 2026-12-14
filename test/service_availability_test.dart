import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/demo_app.dart';

import 'package:shared_preferences/shared_preferences.dart';

/// Checks unavailable guest services communicate their status.
void main() {
  testWidgets('guest premium preview does not accept payment details', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(demoApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Premium'), 160);
    await tester.tap(find.text('Premium'));
    await tester.pumpAndSettle();
    expect(
      find.text('Subscriptions and payments are unavailable.'),
      findsOneWidget,
    );
    expect(find.byType(TextField), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

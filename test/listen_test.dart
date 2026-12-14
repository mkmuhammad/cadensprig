import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/demo_app.dart';

/// Checks podcast discovery and feature navigation from Listen.
void main() {
  testWidgets('a first visit opens the catalog and its featured detail', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(demoApp());
    await tester.pumpAndSettle();
    expect(find.text('Featured podcast'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.text('Featured podcast'));
    await tester.pumpAndSettle();
    expect(find.text('Open Air'), findsWidgets);
    await tester.scrollUntilVisible(find.text('Related'), 100);
    await tester.pumpAndSettle();
    expect(find.text('Related'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Featured podcast'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('navigation uses a rail on wide layouts', (tester) async {
    tester.view.physicalSize = const Size(1024, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(demoApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

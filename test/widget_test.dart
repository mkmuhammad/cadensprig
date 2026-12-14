import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/demo_app.dart';

/// Protects the separation between the active shell and the legacy route gallery.
void main() {
  testWidgets('the active app does not expose the legacy screen gallery', (
    tester,
  ) async {
    await tester.pumpWidget(demoApp());
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(
      (app.routes ?? {}).containsKey('/app_navigation_screen'),
      isFalse,
    );
    expect((app.routes ?? {}).containsKey('/splash_screen'), isFalse);
    expect(find.text('Featured podcast'), findsOneWidget);
  });
}

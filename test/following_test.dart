import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podcast_ai/data/library/preferences_library_repository.dart';

import 'support/demo_app.dart';

import 'package:shared_preferences/shared_preferences.dart';

/// Exercises following and unfollowing from search and the Library.
void main() {
  testWidgets('follow a creator from search and find it in Library', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(demoApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'ariana');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Artists'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ariana Grande'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Follow'));
    await tester.pumpAndSettle();
    expect(find.text('Unfollow'), findsOneWidget);
    expect((await PreferencesLibraryRepository().read()).saved, [
      'ariana-grande',
    ]);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Ariana Grande'), 100);
    expect(find.text('Following'), findsOneWidget);
    expect(find.text('Ariana Grande'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

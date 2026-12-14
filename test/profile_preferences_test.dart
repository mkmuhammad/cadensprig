import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podcast_ai/data/settings/preferences_settings_repository.dart';
import 'package:podcast_ai/domain/settings/settings_repository.dart';

import 'support/demo_app.dart';

import 'package:shared_preferences/shared_preferences.dart';

/// Checks appearance fallback and persistence through the profile.
void main() {
  test('an unknown appearance falls back to the device setting', () async {
    SharedPreferences.setMockInitialValues({'tunecast.appearance': 'invalid'});
    final repository = PreferencesSettingsRepository();
    expect(await repository.readAppearance(), Appearance.system);
    await repository.writeAppearance(Appearance.light);
    expect(await repository.readAppearance(), Appearance.light);
  });

  testWidgets('a guest can choose a persistent dark appearance', (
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
    expect(find.text('Browsing as a guest'), findsOneWidget);
    await tester.tap(find.text('Appearance'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    final appBar = tester.element(find.byType(AppBar));
    expect(Theme.of(appBar).brightness, Brightness.dark);
    expect(
      await PreferencesSettingsRepository().readAppearance(),
      Appearance.dark,
    );
    expect(tester.takeException(), isNull);
  });
}

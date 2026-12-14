import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podcast_ai/data/settings/preferences_settings_repository.dart';
import 'package:podcast_ai/domain/settings/settings_repository.dart';

import 'support/demo_app.dart';

import 'package:shared_preferences/shared_preferences.dart';

/// Exercises local playback preferences and downloads availability.
void main() {
  test('listening defaults and preferences round-trip locally', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = PreferencesSettingsRepository();
    final defaults = await repository.readListening();
    expect(defaults.audioQuality, AudioQuality.automatic);
    expect(defaults.wifiDownloadsOnly, isTrue);
    await repository.writeListening(
      defaults.copyWith(dataSaver: true, autoplay: true),
    );
    final stored = await repository.readListening();
    expect(stored.dataSaver, isTrue);
    expect(stored.autoplay, isTrue);
  });

  testWidgets('a listener can set quality and see download availability', (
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
    await tester.tap(find.text('Playback'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('High'));
    await tester.pumpAndSettle();
    expect(
      (await PreferencesSettingsRepository().readListening()).audioQuality,
      AudioQuality.high,
    );

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Downloads'));
    await tester.pumpAndSettle();
    expect(find.text('No downloads'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

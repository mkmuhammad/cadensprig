import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podcast_ai/data/settings/preferences_language_repository.dart';
import 'package:podcast_ai/domain/settings/app_language.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/demo_app.dart';

/// Checks UI translation, language persistence and the device fallback.
void main() {
  test('unknown language preferences use the device setting', () async {
    SharedPreferences.setMockInitialValues({'tunecast.language': 'unknown'});
    final repository = PreferencesLanguageRepository();
    expect(await repository.read(), AppLanguage.system);
    await repository.write(AppLanguage.french);
    expect(await repository.read(), AppLanguage.french);
  });

  testWidgets('language changes immediately and persists across app launches', (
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
    await tester.scrollUntilVisible(find.text('Language'), 180);
    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();

    for (final (option, title) in [
      ('Deutsch', 'Sprache'),
      ('Français', 'Langue'),
      ('Español', 'Idioma'),
    ]) {
      await tester.tap(find.text(option));
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
    }
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Biblioteca'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.pumpWidget(demoApp());
    await tester.pumpAndSettle();
    expect(find.text('Escuchar'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podcast_ai/data/settings/preferences_settings_repository.dart';
import 'package:podcast_ai/domain/settings/settings_repository.dart';

import 'support/demo_app.dart';

import 'package:shared_preferences/shared_preferences.dart';

/// Checks notification controls and the guest inbox.
void main() {
  test('saved notification topics ignore unknown channels', () async {
    SharedPreferences.setMockInitialValues({
      'tunecast.notifications': ['newEpisodes.email', 'offers.unknown'],
    });
    final preferences = await PreferencesSettingsRepository()
        .readNotifications();
    expect(preferences, {
      (
        topic: NotificationTopic.newEpisodes,
        channel: NotificationChannel.email,
      ),
    });
  });

  testWidgets('filter the inbox and update episode notifications', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(demoApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Podcasts'));
    await tester.pumpAndSettle();
    expect(find.text('No podcast updates'), findsOneWidget);
    await tester.tap(find.text('Notification settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New episodes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Push'));
    await tester.pumpAndSettle();

    expect(await PreferencesSettingsRepository().readNotifications(), {
      (topic: NotificationTopic.newEpisodes, channel: NotificationChannel.push),
    });
    expect(
      tester
          .widget<CheckboxListTile>(
            find.widgetWithText(CheckboxListTile, 'Push'),
          )
          .value,
      isTrue,
    );
    expect(tester.takeException(), isNull);
  });
}

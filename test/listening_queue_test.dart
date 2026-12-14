import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podcast_ai/data/library/preferences_library_repository.dart';

import 'support/demo_app.dart';

import 'package:podcast_ai/presentation/library/library_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Exercises queue storage, ordering and queue navigation.
void main() {
  test('queue order persists and duplicate adds have no effect', () async {
    SharedPreferences.setMockInitialValues({
      'tunecast.library': '{"saved":["starboy"],"playlists":[]}',
    });
    final repository = PreferencesLibraryRepository();
    final library = LibraryModel(repository);
    addTearDown(library.dispose);
    await library.load();
    expect(library.queue, isEmpty);
    await library.addToQueue('starboy');
    await library.addToQueue('finding-perspective');
    await library.addToQueue('starboy');
    await library.moveUpInQueue('finding-perspective');
    final stored = await repository.read();
    expect(stored.queue, ['finding-perspective', 'starboy']);
    expect(stored.saved, ['starboy']);
  });

  testWidgets('queue an episode, open its queue and remove it', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(demoApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Featured podcast'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Add to queue'));
    await tester.tap(find.text('Add to queue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View queue'));
    await tester.pumpAndSettle();
    expect(find.text('Finding perspective'), findsOneWidget);

    await tester.tap(find.byTooltip('Queue actions for Finding perspective'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove from queue'));
    await tester.pumpAndSettle();
    expect(
      find.text('Add a song or episode from its detail page.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}

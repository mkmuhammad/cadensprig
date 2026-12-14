import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podcast_ai/data/library/preferences_library_repository.dart';

import 'support/demo_app.dart';

import 'package:podcast_ai/presentation/library/library_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Exercises playlist creation, validation and item membership.
void main() {
  test('playlist names are unique and repeated adds keep one item', () async {
    SharedPreferences.setMockInitialValues({});
    final library = LibraryModel(PreferencesLibraryRepository());
    addTearDown(library.dispose);
    await library.load();
    await library.createPlaylist('   Early mix   ');
    await library.createPlaylist('early MIX');
    await library.addToPlaylist('Early mix', 'starboy');
    await library.addToPlaylist('Early mix', 'starboy');
    expect(library.playlists.single.name, 'Early mix');
    expect(library.playlists.single.mediaIds, ['starboy']);

    await library.removeFromPlaylist('Early mix', 'starboy');
    expect(library.playlists.single.mediaIds, isEmpty);
  });

  testWidgets('a listener can create a playlist from a media detail', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(demoApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Featured podcast'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add to playlist'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a name.'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'Weekend queue');
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Weekend queue'));
    await tester.pumpAndSettle();
    expect(find.text('Finding perspective'), findsOneWidget);

    await tester.tap(
      find.byTooltip('Remove Finding perspective from playlist'),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Add songs and episodes from their detail pages.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}

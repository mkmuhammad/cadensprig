import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podcast_ai/data/library/preferences_library_repository.dart';
import 'package:podcast_ai/domain/library/library_repository.dart';

import 'support/demo_app.dart';

import 'package:podcast_ai/presentation/library/library_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Repository implements LibraryRepository {
  LibrarySnapshot snapshot = LibrarySnapshot(saved: ['starboy', 'starboy']);
  bool failWrites = false;

  @override
  Future<LibrarySnapshot> read() async => snapshot;

  @override
  Future<void> write(LibrarySnapshot next) async {
    if (failWrites) throw StateError('storage unavailable');
    snapshot = next;
  }
}

/// Exercises local saving and removing a catalog entry.
void main() {
  test(
    'saved items load, and a failed write preserves the saved selection',
    () async {
      final repository = _Repository();
      final library = LibraryModel(repository);
      addTearDown(library.dispose);
      await library.load();
      expect(library.saved, ['starboy']);

      repository.failWrites = true;
      await library.toggle('starboy');
      expect(library.saved, ['starboy']);
      expect(library.failed, isTrue);

      repository.failWrites = false;
      await library.toggle('starboy');
      expect(library.saved, isEmpty);
      expect(library.failed, isFalse);
    },
  );

  test('library persistence reads the previous saved items format', () async {
    SharedPreferences.setMockInitialValues({
      'tunecast.savedMedia': ['starboy', 'open-air'],
    });
    final repository = PreferencesLibraryRepository();
    final previous = await repository.read();
    expect(previous.saved, ['starboy', 'open-air']);
    await repository.write(
      previous.copyWith(
        playlists: [
          LocalPlaylist(name: 'Mix', mediaIds: ['starboy']),
        ],
      ),
    );
    final updated = await repository.read();
    expect(updated.saved, previous.saved);
    expect(updated.playlists.single.mediaIds, ['starboy']);
  });

  testWidgets('save a detail, find it in Library, and remove it', (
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
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Remove from saved'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    expect(find.text('Finding perspective'), findsOneWidget);

    await tester.tap(find.text('Finding perspective'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove from saved'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Your saved items will appear here.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

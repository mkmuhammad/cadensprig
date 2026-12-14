import 'package:flutter_test/flutter_test.dart';
import 'package:podcast_ai/data/library/preferences_library_repository.dart';
import 'package:podcast_ai/domain/catalog/catalog.dart';
import 'package:podcast_ai/presentation/library/library_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Verifies saved audio remains resolvable without the live catalog.
void main() {
  test(
    'saved, queued and playlist audio resolves without a live catalog',
    () async {
      SharedPreferences.setMockInitialValues({});
      final item = MediaItem(
        id: 'public-track',
        kind: MediaKind.song,
        title: 'Track',
        creator: 'Artist',
        artwork: '',
        description: '',
        genre: 'Jazz',
        audioUrl: Uri.parse('https://example.com/audio.mp3'),
      );
      final catalog = Catalog([]);
      final first = LibraryModel(PreferencesLibraryRepository());
      addTearDown(first.dispose);
      await first.load();
      await first.toggle(item.id, item: item);
      await first.addToQueue(item.id, item: item);
      await first.createPlaylist('Favorites', mediaId: item.id, item: item);

      final second = LibraryModel(PreferencesLibraryRepository());
      addTearDown(second.dispose);
      await second.load();
      expect(second.saved, [item.id]);
      expect(second.queue, [item.id]);
      expect(second.playlists.single.mediaIds, [item.id]);
      expect(second.find(catalog, item.id)?.audioUrl, item.audioUrl);
      expect(second.find(catalog, item.id)?.genre, 'Jazz');

      await second.toggle(item.id);
      await second.removeFromQueue(item.id);
      expect(second.find(catalog, item.id), isNotNull);
      await second.removeFromPlaylist('Favorites', item.id);
      expect(second.find(catalog, item.id), isNull);
    },
  );
}

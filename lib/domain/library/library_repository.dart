import '../catalog/catalog.dart';

/// A user-named collection that retains the order of its media IDs.
class LocalPlaylist {
  LocalPlaylist({required this.name, Iterable<String> mediaIds = const []})
    : mediaIds = List.unmodifiable(mediaIds);

  final String name;
  final List<String> mediaIds;
}

/// An immutable snapshot of the device library and metadata needed to reopen audio.
class LibrarySnapshot {
  LibrarySnapshot({
    Iterable<String> saved = const [],
    Iterable<String> queue = const [],
    Iterable<LocalPlaylist> playlists = const [],
    Map<String, MediaItem> audioEntries = const {},
  }) : saved = List.unmodifiable(saved.toSet()),
       queue = List.unmodifiable(queue.toSet()),
       playlists = List.unmodifiable(playlists),
       audioEntries = Map.unmodifiable(audioEntries);

  final List<String> saved;
  final List<String> queue;
  final List<LocalPlaylist> playlists;
  final Map<String, MediaItem> audioEntries;

  LibrarySnapshot copyWith({
    Iterable<String>? saved,
    Iterable<String>? queue,
    Iterable<LocalPlaylist>? playlists,
    Map<String, MediaItem>? audioEntries,
  }) => LibrarySnapshot(
    saved: saved ?? this.saved,
    queue: queue ?? this.queue,
    playlists: playlists ?? this.playlists,
    audioEntries: audioEntries ?? this.audioEntries,
  );
}

/// Persists the user’s collection as a single snapshot.
abstract interface class LibraryRepository {
  Future<LibrarySnapshot> read();

  Future<void> write(LibrarySnapshot snapshot);
}

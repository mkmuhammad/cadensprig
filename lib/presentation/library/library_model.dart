import 'package:flutter/foundation.dart';

import '../../domain/catalog/catalog.dart';
import '../../domain/library/library_repository.dart';

/// Coordinates local collection edits and resolves saved audio after catalog changes.
class LibraryModel extends ChangeNotifier {
  LibraryModel(this._repository);

  final LibraryRepository _repository;
  LibrarySnapshot _snapshot = LibrarySnapshot();
  bool _ready = false;
  bool _busy = false;
  bool _failed = false;
  bool _disposed = false;

  List<String> get saved => _snapshot.saved;
  List<String> get queue => _snapshot.queue;
  List<LocalPlaylist> get playlists => _snapshot.playlists;
  MediaItem? find(Catalog catalog, String id) =>
      catalog.find(id) ?? _snapshot.audioEntries[id];
  bool get ready => _ready;
  bool get busy => _busy;
  bool get failed => _failed;

  Future<void> load() async {
    if (_busy || _ready) return;
    _begin();
    try {
      _snapshot = await _repository.read();
      _ready = true;
    } catch (_) {
      _failed = true;
    } finally {
      _finish();
    }
  }

  Future<void> toggle(String id, {MediaItem? item}) => _update(
    _snapshot.copyWith(
      saved: saved.contains(id)
          ? saved.where((savedId) => savedId != id)
          : [id, ...saved],
    ),
    item: item,
  );

  Future<void> addToQueue(String id, {MediaItem? item}) async {
    if (queue.contains(id)) return;
    await _update(_snapshot.copyWith(queue: [...queue, id]), item: item);
  }

  Future<void> removeFromQueue(String id) =>
      _update(_snapshot.copyWith(queue: queue.where((entry) => entry != id)));

  Future<void> moveUpInQueue(String id) async {
    final index = queue.indexOf(id);
    if (index <= 0) return;
    final next = List.of(queue)
      ..removeAt(index)
      ..insert(index - 1, id);
    await _update(_snapshot.copyWith(queue: next));
  }

  String? playlistNameError(String value) {
    final name = value.trim();
    if (name.isEmpty) return 'Enter a name.';
    if (playlists.any(
      (playlist) => playlist.name.toLowerCase() == name.toLowerCase(),
    )) {
      return 'A playlist with that name already exists.';
    }
    return null;
  }

  Future<void> createPlaylist(
    String name, {
    String? mediaId,
    MediaItem? item,
  }) async {
    if (playlistNameError(name) != null) return;
    await _update(
      _snapshot.copyWith(
        playlists: [
          LocalPlaylist(name: name.trim(), mediaIds: [?mediaId]),
          ...playlists,
        ],
      ),
      item: item,
    );
  }

  Future<void> addToPlaylist(String name, String id, {MediaItem? item}) =>
      _editPlaylist(
        name,
        (ids) => ids.contains(id) ? ids : [...ids, id],
        item: item,
      );

  Future<void> removeFromPlaylist(String name, String id) =>
      _editPlaylist(name, (ids) => ids.where((savedId) => savedId != id));

  Future<void> _editPlaylist(
    String name,
    Iterable<String> Function(List<String>) edit, {
    MediaItem? item,
  }) => _update(
    _snapshot.copyWith(
      playlists: [
        for (final playlist in playlists)
          if (playlist.name == name)
            LocalPlaylist(name: name, mediaIds: edit(playlist.mediaIds))
          else
            playlist,
      ],
    ),
    item: item,
  );

  /// Writes one snapshot and retains audio metadata while any collection references it.
  Future<void> _update(LibrarySnapshot next, {MediaItem? item}) async {
    if (_busy || !_ready) return;
    _begin();
    try {
      final referencedIds = {
        ...next.saved,
        ...next.queue,
        for (final playlist in next.playlists) ...playlist.mediaIds,
      };
      final updated = next.copyWith(
        audioEntries: {
          for (final entry in next.audioEntries.entries)
            if (referencedIds.contains(entry.key)) entry.key: entry.value,
          if (item != null &&
              item.audioUrl != null &&
              referencedIds.contains(item.id))
            item.id: item,
        },
      );
      await _repository.write(updated);
      _snapshot = updated;
    } catch (_) {
      _failed = true;
    } finally {
      _finish();
    }
  }

  void _begin() {
    _busy = true;
    _failed = false;
    notifyListeners();
  }

  void _finish() {
    _busy = false;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

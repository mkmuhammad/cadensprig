import '../catalog/catalog.dart';

/// Searches an audio provider for publicly playable songs.
abstract interface class MusicRepository {
  Future<List<MediaItem>> search(String query);
}

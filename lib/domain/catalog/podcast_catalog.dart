import '../podcasts/podcast_feed.dart';
import 'catalog.dart';

/// Builds a show with its playable episodes, using RSS GUIDs where available.
Catalog catalogFromFeed(Uri source, PodcastFeed feed) {
  final showId = 'show:$source';
  final episodes = <String, MediaItem>{};
  for (final episode in feed.episodes) {
    final guid = episode.guid;
    final identity = guid == null || guid.isEmpty
        ? episode.audioUrl.removeFragment().toString()
        : guid;
    final id = '$showId:episode:$identity';
    episodes.putIfAbsent(
      id,
      () => MediaItem(
        id: id,
        kind: MediaKind.episode,
        title: episode.title,
        creator: feed.title,
        artwork: '',
        artworkUrl: episode.artwork ?? feed.artwork,
        description: '',
        audioUrl: episode.audioUrl,
      ),
    );
  }
  return Catalog([
    ...episodes.values,
    MediaItem(
      id: showId,
      kind: MediaKind.podcast,
      title: feed.title,
      creator: '',
      artwork: '',
      artworkUrl: feed.artwork,
      description: '',
      relatedIds: List.unmodifiable(episodes.keys),
    ),
  ]);
}

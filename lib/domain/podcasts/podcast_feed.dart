/// A playable audio enclosure with the publisher’s title, identity and artwork.
class PodcastEpisode {
  const PodcastEpisode({
    required this.title,
    required this.audioUrl,
    this.guid,
    this.artwork,
  });

  final String title;
  final Uri audioUrl;
  final String? guid;
  final Uri? artwork;
}

/// Podcast channel metadata and the playable episodes from its RSS feed.
class PodcastFeed {
  PodcastFeed({
    required this.title,
    required Iterable<PodcastEpisode> episodes,
    this.artwork,
  }) : episodes = List.unmodifiable(episodes);

  final String title;
  final List<PodcastEpisode> episodes;
  final Uri? artwork;
}

/// Fetches the published episode list for a podcast feed URL.
abstract interface class PodcastFeedRepository {
  Future<PodcastFeed> load(Uri feedUrl);
}

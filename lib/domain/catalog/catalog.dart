/// Distinguishes playable audio, shows and other catalog entities.
enum MediaKind {
  song,
  episode,
  podcast,
  artist,
  album,
  playlist,
  profile,
  chart;

  bool get isAudio => this == song || this == episode;

  bool get canFollow => this == artist || this == podcast || this == profile;
}

/// Carries source identity, presentation metadata and an optional full audio URL.
class MediaItem {
  const MediaItem({
    required this.id,
    required this.kind,
    required this.title,
    required this.creator,
    required this.artwork,
    required this.description,
    this.relatedIds = const [],
    this.audioUrl,
    this.genre,
    this.artworkUrl,
  });

  final String id;
  final MediaKind kind;
  final String title;
  final String creator;
  final String artwork;
  final String description;
  final List<String> relatedIds;
  final Uri? audioUrl;
  final String? genre;
  final Uri? artworkUrl;
}

/// An immutable set of display items with ID lookup and case-insensitive text search.
class Catalog {
  Catalog(Iterable<MediaItem> items)
    : items = List.unmodifiable(items),
      _byId = Map.unmodifiable({for (final item in items) item.id: item});

  final List<MediaItem> items;
  final Map<String, MediaItem> _byId;

  MediaItem? find(String id) => _byId[id];

  /// Matches every query term against the combined title and creator.
  List<MediaItem> search(String query, {MediaKind? kind}) {
    final words = query.toLowerCase().trim().split(RegExp(r'\s+'));
    return [
      for (final item in items)
        if ((kind == null || item.kind == kind) &&
            words.every('${item.title} ${item.creator}'.toLowerCase().contains))
          item,
    ];
  }
}

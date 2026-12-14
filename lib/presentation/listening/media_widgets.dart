import 'package:flutter/material.dart';

import '../../localization/ui_strings.dart';

import '../../domain/catalog/catalog.dart';
import '../podcasts/podcast_player_page.dart';

/// Looks up the localized label for a catalog item’s media kind.
String mediaKindLabel(BuildContext context, MediaKind kind) =>
    context.ui(switch (kind) {
      MediaKind.song => 'Song',
      MediaKind.episode => 'Episode',
      MediaKind.podcast => 'Podcast',
      MediaKind.artist => 'Artist',
      MediaKind.album => 'Album',
      MediaKind.playlist => 'Playlist',
      MediaKind.profile => 'Profile',
      MediaKind.chart => 'Chart',
    });

/// Displays provider artwork, legacy bundled artwork or the standard fallback.
class MediaCover extends StatelessWidget {
  const MediaCover({super.key, required this.item, this.fit = BoxFit.cover});

  final MediaItem item;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (item.artwork.isEmpty) return PodcastArtwork(url: item.artworkUrl);
    return ClipRRect(
      borderRadius: BorderRadius.circular(
        item.kind == MediaKind.artist || item.kind == MediaKind.profile
            ? 200
            : 12,
      ),
      child: Image.asset(
        item.artwork,
        fit: fit,
        excludeFromSemantics: true,
        errorBuilder: (context, error, stackTrace) => ColoredBox(
          color: Theme.of(context).colorScheme.surfaceContainer,
          child: const Center(child: Icon(Icons.headphones_outlined)),
        ),
      ),
    );
  }
}

/// Shows catalog metadata and indicates whether tapping opens playback or item details.
class MediaRow extends StatelessWidget {
  const MediaRow({super.key, required this.item, required this.onTap});

  final MediaItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 3),
    leading: SizedBox.square(dimension: 48, child: MediaCover(item: item)),
    title: Text(item.title),
    subtitle: Text(
      [
        mediaKindLabel(context, item.kind),
        if (item.creator.isNotEmpty &&
            item.creator != mediaKindLabel(context, item.kind))
          item.creator,
        if (item.genre case final genre? when genre.isNotEmpty) genre,
      ].join(' · '),
    ),
    trailing: Icon(
      item.audioUrl != null ? Icons.play_circle_outline : Icons.chevron_right,
      semanticLabel: item.audioUrl != null
          ? context.ui(
              item.kind == MediaKind.song ? 'Play track' : 'Play episode',
            )
          : null,
    ),
    onTap: onTap,
  );
}

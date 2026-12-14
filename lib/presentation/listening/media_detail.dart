import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../localization/ui_strings.dart';

import '../../domain/catalog/catalog.dart';
import '../podcasts/podcast_playback_scope.dart';
import '../podcasts/podcast_player_page.dart';
import '../library/library_scope.dart';
import '../library/playlist_page.dart';
import '../library/listening_queue_page.dart';
import 'media_widgets.dart';

/// Displays non-playable catalog details and passes playable media to the shared player.
class MediaDetail extends StatelessWidget {
  const MediaDetail({super.key, required this.item, required this.catalog});

  final MediaItem item;
  final Catalog catalog;

  /// Opens the appropriate route and starts supported media automatically on mobile.
  static Future<void> open(
    BuildContext context,
    MediaItem item,
    Catalog catalog,
  ) async {
    final audioUrl = item.audioUrl;
    final Widget page;
    if (audioUrl != null) {
      PodcastPlaybackScope.of(
        context,
        listen: false,
      ).open(item, autoplay: !kIsWeb);
      page = PodcastPlayerPage(
        item: item,
        actions: _MediaActions(item: item, catalog: catalog),
      );
    } else {
      page = MediaDetail(item: item, catalog: catalog);
    }
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(mediaKindLabel(context, item.kind))),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 290),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: MediaCover(item: item),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  item.title,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                if (item.creator.isNotEmpty)
                  Text(item.creator, style: theme.textTheme.titleMedium),
                if (item.description.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(item.description, style: theme.textTheme.bodyLarge),
                ],
                const SizedBox(height: 16),
                _MediaActions(item: item, catalog: catalog),
                if (item.kind.isAudio)
                  const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: UiText('Audio is unavailable for this item.'),
                  ),
                if (item.relatedIds.isNotEmpty) ...[
                  const SizedBox(height: 28),
                  Text(
                    context.ui(
                      item.kind == MediaKind.podcast && item.artwork.isEmpty
                          ? 'Episodes'
                          : 'Related',
                    ),
                    style: theme.textTheme.titleLarge,
                  ),
                  for (final related
                      in item.relatedIds.map(catalog.find).nonNulls)
                    MediaRow(
                      item: related,
                      onTap: () => open(context, related, catalog),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MediaActions extends StatelessWidget {
  const _MediaActions({required this.item, required this.catalog});

  final MediaItem item;
  final Catalog catalog;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final library = LibraryScope.of(context);
    final saved = library.saved.contains(item.id);
    final isQueued = library.queue.contains(item.id);
    final saveLabel = switch ((item.kind.canFollow, saved)) {
      (true, true) => 'Unfollow',
      (true, false) => 'Follow',
      (false, true) => 'Remove from saved',
      (false, false) => 'Save',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 6,
          children: [
            FilledButton.icon(
              onPressed: library.ready && !library.busy
                  ? () => library.toggle(item.id, item: item)
                  : null,
              icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
              label: Text(context.ui(saveLabel)),
            ),
            if (item.kind.isAudio)
              OutlinedButton.icon(
                onPressed: library.ready && !library.busy
                    ? () => addMediaToPlaylist(context, library, item)
                    : null,
                icon: const Icon(Icons.playlist_add),
                label: const UiText('Add to playlist'),
              ),
            if (item.kind.isAudio)
              OutlinedButton.icon(
                onPressed: !library.ready || library.busy
                    ? null
                    : isQueued
                    ? () => ListeningQueuePage.open(context, catalog)
                    : () => library.addToQueue(item.id, item: item),
                icon: Icon(isQueued ? Icons.queue_music : Icons.add_to_queue),
                label: Text(
                  context.ui(isQueued ? 'View queue' : 'Add to queue'),
                ),
              ),
          ],
        ),
        if (library.failed)
          Text(
            context.ui(
              library.ready
                  ? 'Couldn’t update the library. Try again.'
                  : 'Saved items are temporarily unavailable.',
            ),
            style: TextStyle(color: theme.colorScheme.error),
          ),
      ],
    );
  }
}

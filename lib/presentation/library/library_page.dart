import '../../widgets/app_loading.dart';

import 'package:flutter/material.dart';

import '../../localization/ui_strings.dart';

import '../listening/destination_title.dart';

import '../../domain/catalog/catalog.dart';
import '../../domain/library/listening_history_repository.dart';
import '../listening/media_detail.dart';
import '../listening/media_widgets.dart';
import '../preferences/listening_preferences_page.dart';
import '../preferences/settings_model.dart';
import '../preferences/settings_page.dart';
import 'library_scope.dart';
import 'listening_queue_page.dart';
import 'listening_history_page.dart';
import 'playlist_page.dart';

/// Shows local listening history, queue, playlists, saved audio and followed shows.
class LibraryPage extends StatelessWidget {
  const LibraryPage({
    super.key,
    required this.catalog,
    required this.onBrowse,
    required this.settings,
    required this.history,
  });

  final Catalog catalog;
  final SettingsModel settings;
  final ListeningHistoryRepository history;
  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final library = LibraryScope.of(context);
    final queueCount = library.queue
        .map((id) => library.find(catalog, id))
        .nonNulls
        .length;
    final items = library.saved.map((id) => library.find(catalog, id)).nonNulls;
    final saved = items.where((item) => !item.kind.canFollow);
    final following = items.where((item) => item.kind.canFollow);
    return ListView(
      key: const PageStorageKey('library-scroll'),
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
      children: [
        const DestinationTitle('Library'),
        const SizedBox(height: 14),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.queue_music),
          title: const UiText('Queue'),
          subtitle: Text(
            queueCount == 1
                ? context.ui('1 item')
                : context
                      .ui('{count} items')
                      .replaceAll('{count}', '$queueCount'),
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => ListeningQueuePage.open(context, catalog),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.download_outlined),
          title: const UiText('Downloads'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => SettingsPage.open(
            context,
            ListeningPreferencesPage(settings: settings, showDownloads: true),
          ),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.history),
          title: const UiText('Listening history'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => SettingsPage.open(
            context,
            ListeningHistoryPage(repository: history, catalog: catalog),
          ),
        ),
        const SizedBox(height: 12),
        OverflowBar(
          alignment: MainAxisAlignment.spaceBetween,
          overflowAlignment: OverflowBarAlignment.start,
          spacing: 8,
          children: [
            UiText('Playlists', style: theme.textTheme.headlineSmall),
            TextButton.icon(
              onPressed: library.ready && !library.busy
                  ? () async {
                      final name = await askForPlaylistName(context, library);
                      if (name != null && context.mounted) {
                        await library.createPlaylist(name);
                      }
                    }
                  : null,
              icon: const Icon(Icons.add),
              label: const UiText('New playlist'),
            ),
          ],
        ),
        for (final playlist in library.playlists)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.queue_music),
            title: Text(playlist.name),
            subtitle: Text(
              playlist.mediaIds
                          .where((id) => library.find(catalog, id) != null)
                          .length ==
                      1
                  ? context.ui('1 item')
                  : context
                        .ui('{count} items')
                        .replaceAll(
                          '{count}',
                          '${playlist.mediaIds.where((id) => library.find(catalog, id) != null).length}',
                        ),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    PlaylistPage(name: playlist.name, catalog: catalog),
              ),
            ),
          ),
        if (library.ready && library.failed)
          const UiText('Couldn’t update the library. Try again.'),
        const SizedBox(height: 22),
        UiText('Saved', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 8),
        if (library.busy && !library.ready)
          const AppLoading(label: 'Loading saved media')
        else if (!library.ready && library.failed) ...[
          const UiText('Saved items couldn’t be loaded.'),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: library.load,
              child: const UiText('Try again'),
            ),
          ),
        ] else if (saved.isEmpty)
          Card(
            elevation: 0,
            margin: EdgeInsets.zero,
            color: theme.colorScheme.surfaceContainer,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.bookmark_border, color: theme.colorScheme.primary),
                  const SizedBox(height: 10),
                  UiText(
                    'Your saved items will appear here.',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  const UiText(
                    'Save songs, episodes and collections from their detail pages.',
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: onBrowse,
                    child: const UiText('Browse the catalog'),
                  ),
                ],
              ),
            ),
          )
        else
          for (final item in saved)
            MediaRow(
              item: item,
              onTap: () => MediaDetail.open(context, item, catalog),
            ),
        if (library.ready) ...[
          const SizedBox(height: 22),
          UiText('Following', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          if (following.isEmpty)
            const UiText(
              'Artists, podcasts and profiles you follow appear here.',
            ),
          for (final item in following)
            MediaRow(
              item: item,
              onTap: () => MediaDetail.open(context, item, catalog),
            ),
        ],
      ],
    );
  }
}

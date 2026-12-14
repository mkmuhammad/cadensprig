import '../../widgets/app_loading.dart';

import 'package:flutter/material.dart';

import '../../localization/ui_strings.dart';

import '../../domain/catalog/catalog.dart';
import '../../domain/library/listening_history_repository.dart';
import '../../domain/music/music_repository.dart';
import '../library/library_page.dart';
import '../preferences/inbox_page.dart';
import '../preferences/profile_hub.dart';
import '../preferences/settings_model.dart';
import '../preferences/settings_page.dart';
import '../search/search_model.dart';
import '../search/search_page.dart';
import '../podcasts/podcast_playback_scope.dart';
import '../podcasts/podcast_player_page.dart';
import 'app_brand.dart';
import 'listen_page.dart';
import 'media_detail.dart';

enum _Destination {
  listen('Listen', Icons.headphones_outlined, Icons.headphones),
  search('Search', Icons.search, Icons.manage_search),
  library('Library', Icons.bookmarks_outlined, Icons.bookmarks),
  profile('Profile', Icons.person_outline, Icons.person);

  const _Destination(this.label, this.icon, this.selectedIcon);

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// Hosts the four top-level destinations and keeps playback controls available
/// through the mini-player when the full player is closed.
class ListeningShell extends StatefulWidget {
  const ListeningShell({
    super.key,
    required this.catalog,
    required this.settings,
    required this.history,
    this.music,
    this.loading = false,
    this.onRetry,
  });

  final Catalog catalog;
  final SettingsModel settings;
  final ListeningHistoryRepository history;
  final MusicRepository? music;
  final bool loading;
  final VoidCallback? onRetry;

  @override
  State<ListeningShell> createState() => _ListeningShellState();
}

class _ListeningShellState extends State<ListeningShell> {
  final _pageStorage = PageStorageBucket();
  late final _search = SearchModel(widget.catalog, music: widget.music);
  _Destination _destination = _Destination.listen;

  void _select(int index) {
    setState(() => _destination = _Destination.values[index]);
  }

  @override
  void didUpdateWidget(covariant ListeningShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.catalog != widget.catalog) _search.catalog = widget.catalog;
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final playback = PodcastPlaybackScope.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 760;
    final page = switch (_destination) {
      _Destination.listen => ListenPage(
        catalog: widget.catalog,
        loading: widget.loading,
        onRetry: widget.onRetry,
      ),
      _Destination.search => SearchPage(model: _search),
      _Destination.library => LibraryPage(
        catalog: widget.catalog,
        settings: widget.settings,
        history: widget.history,
        onBrowse: () => _select(_Destination.search.index),
      ),
      _Destination.profile => ProfileHub(settings: widget.settings),
    };
    return Scaffold(
      appBar: AppBar(
        title: const AppBrand(),
        actions: [
          IconButton(
            tooltip: context.ui('Notifications'),
            onPressed: () => SettingsPage.open(
              context,
              InboxPage(settings: widget.settings),
            ),
            icon: const Icon(Icons.notifications_none),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: wide,
        child: Row(
          children: [
            if (wide)
              NavigationRail(
                selectedIndex: _destination.index,
                onDestinationSelected: _select,
                labelType: NavigationRailLabelType.all,
                scrollable: true,
                destinations: [
                  for (final item in _Destination.values)
                    NavigationRailDestination(
                      icon: Icon(item.icon),
                      selectedIcon: Icon(item.selectedIcon),
                      label: Text(context.ui(item.label)),
                    ),
                ],
              ),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Column(
                    children: [
                      Expanded(
                        child: PageStorage(bucket: _pageStorage, child: page),
                      ),
                      if (playback.item case final item?)
                        Material(
                          color: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHigh,
                          child: ListTile(
                            leading: SizedBox.square(
                              dimension: 42,
                              child: PodcastArtwork(url: item.artworkUrl),
                            ),
                            title: Text(
                              item.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: const UiText('Now playing'),
                            onTap: () =>
                                MediaDetail.open(context, item, widget.catalog),
                            trailing: playback.loading
                                ? AppLoading(
                                    compact: true,
                                    label: item.kind == MediaKind.song
                                        ? 'Loading track'
                                        : 'Loading episode',
                                  )
                                : IconButton(
                                    tooltip: context.ui(
                                      playback.failed
                                          ? 'Retry audio'
                                          : playback.state.playing
                                          ? (item.kind == MediaKind.song
                                                ? 'Pause track'
                                                : 'Pause episode')
                                          : (item.kind == MediaKind.song
                                                ? 'Play track'
                                                : 'Play episode'),
                                    ),
                                    onPressed: playback.failed
                                        ? playback.retry
                                        : playback.toggle,
                                    icon: Icon(
                                      playback.failed
                                          ? Icons.refresh
                                          : playback.state.playing
                                          ? Icons.pause
                                          : Icons.play_arrow,
                                    ),
                                  ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _destination.index,
              onDestinationSelected: _select,
              destinations: [
                for (final item in _Destination.values)
                  NavigationDestination(
                    icon: Icon(item.icon),
                    selectedIcon: Icon(item.selectedIcon),
                    label: context.ui(item.label),
                  ),
              ],
            ),
    );
  }
}

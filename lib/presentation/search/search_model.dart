import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/catalog/catalog.dart';
import '../../domain/music/music_repository.dart';

/// Maps a search category to the media kinds it includes.
enum SearchFilter {
  all('All'),
  music('Songs', [MediaKind.song]),
  podcasts('Podcasts', [MediaKind.podcast, MediaKind.episode]),
  artists('Artists', [MediaKind.artist]),
  albums('Albums', [MediaKind.album]),
  playlists('Playlists', [MediaKind.playlist]),
  profiles('Profiles', [MediaKind.profile]),
  charts('Charts', [MediaKind.chart]);

  const SearchFilter(this.label, [this.kinds = const []]);

  final String label;
  final List<MediaKind> kinds;
}

/// Combines immediate local podcast matches with debounced provider results.
class SearchModel extends ChangeNotifier {
  SearchModel(this.catalog, {this.music});

  Catalog catalog;
  final MusicRepository? music;
  Timer? _debounce;
  int _request = 0;
  bool musicLoading = false;
  bool musicFailed = false;
  List<MediaItem> _tracks = const [];

  bool get musicEnabled => music != null;
  bool get _includeMusic =>
      _filter == SearchFilter.all || _filter == SearchFilter.music;
  bool get needsMusicQuery =>
      musicEnabled && _filter == SearchFilter.music && _query.trim().isEmpty;

  /// Schedules a new provider lookup and discards results from older queries.
  void searchMusic() {
    _debounce?.cancel();
    final request = ++_request;
    final query = _query.trim();
    final repository = music;
    _tracks = const [];
    musicFailed = false;
    musicLoading = repository != null && _includeMusic && query.isNotEmpty;
    if (musicLoading && repository != null) {
      _debounce = Timer(const Duration(milliseconds: 350), () async {
        try {
          final tracks = await repository.search(query);
          if (request != _request) return;
          _tracks = tracks;
        } catch (_) {
          if (request != _request) return;
          musicFailed = true;
        }
        musicLoading = false;
        notifyListeners();
      });
    }
    notifyListeners();
  }

  @override
  void dispose() {
    ++_request;
    _debounce?.cancel();
    super.dispose();
  }

  final List<String> _recent = [];
  String _query = '';
  SearchFilter _filter = SearchFilter.all;

  String get query => _query;
  SearchFilter get filter => _filter;
  List<String> get recent => List.unmodifiable(_recent);
  bool get isBrowsing => _query.trim().isEmpty && _filter == SearchFilter.all;

  List<MediaItem> get results => [
    for (final item in catalog.search(_query))
      if (_filter == SearchFilter.all || _filter.kinds.contains(item.kind))
        item,
    ..._tracks,
  ];

  void setQuery(String value) {
    if (_query == value) return;
    _query = value;
    searchMusic();
  }

  void select(SearchFilter value) {
    if (_filter == value) return;
    _filter = value;
    searchMusic();
  }

  void rememberQuery() {
    final value = _query.trim();
    if (value.isEmpty) return;
    _recent.removeWhere((query) => query.toLowerCase() == value.toLowerCase());
    _recent.insert(0, value);
    if (_recent.length > 5) _recent.removeLast();
    notifyListeners();
  }

  void clearRecent() {
    _recent.clear();
    notifyListeners();
  }
}

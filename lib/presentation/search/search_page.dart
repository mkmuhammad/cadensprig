import '../../widgets/app_loading.dart';

import 'package:flutter/material.dart';

import '../../localization/ui_strings.dart';

import '../listening/destination_title.dart';

import '../listening/media_detail.dart';
import '../listening/media_widgets.dart';
import 'search_model.dart';

/// Presents catalog browsing, category filters and music search feedback.
class SearchPage extends StatefulWidget {
  const SearchPage({super.key, required this.model});

  final SearchModel model;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late final _controller = TextEditingController(text: widget.model.query);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _useQuery(String value) {
    _controller.text = value;
    _controller.selection = TextSelection.collapsed(offset: value.length);
    widget.model.setQuery(value);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.model,
    builder: (context, _) {
      final model = widget.model;
      final results = model.results;
      final filters = [
        for (final filter in SearchFilter.values)
          if (filter == SearchFilter.all ||
              (filter == SearchFilter.music && model.musicEnabled) ||
              model.catalog.items.any(
                (item) => filter.kinds.contains(item.kind),
              ))
            filter,
      ];
      final theme = Theme.of(context);
      return ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
        children: [
          const DestinationTitle('Search'),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            onChanged: model.setQuery,
            onSubmitted: (_) => model.rememberQuery(),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              labelText: context.ui('Search the catalog'),
              hintText: context.ui(
                model.musicEnabled
                    ? 'Podcasts, episodes, songs, or genres'
                    : 'Podcasts and episodes',
              ),
              prefixIcon: const Icon(Icons.search),
              suffixIcon: model.query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: context.ui('Clear search'),
                      onPressed: () => _useQuery(''),
                      icon: const Icon(Icons.close),
                    ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 22),
          if (model.isBrowsing) ...[
            if (model.recent.isNotEmpty) ...[
              OverflowBar(
                alignment: MainAxisAlignment.spaceBetween,
                overflowAlignment: OverflowBarAlignment.start,
                spacing: 8,
                children: [
                  UiText('Recent searches', style: theme.textTheme.titleLarge),
                  TextButton(
                    onPressed: model.clearRecent,
                    child: const UiText('Clear history'),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                children: [
                  for (final query in model.recent)
                    ActionChip(
                      avatar: const Icon(Icons.history, size: 18),
                      label: Text(query),
                      onPressed: () => _useQuery(query),
                    ),
                ],
              ),
              const SizedBox(height: 20),
            ],
            UiText('Browse', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 10),
            _BrowseGrid(onSelect: model.select, filters: filters.skip(1)),
          ] else ...[
            Wrap(
              spacing: 8,
              children: [
                for (final filter in filters)
                  ChoiceChip(
                    label: Text(context.ui(filter.label)),
                    selected: model.filter == filter,
                    onSelected: (_) => model.select(filter),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Semantics(
              liveRegion: true,
              child: Text(
                results.length == 1
                    ? context.ui('1 result')
                    : context
                          .ui('{count} results')
                          .replaceAll('{count}', '${results.length}'),
                style: theme.textTheme.titleMedium,
              ),
            ),
            if (model.musicLoading)
              const AppLoading(label: 'Searching music')
            else if (model.musicFailed)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const UiText('Music search is unavailable.'),
                trailing: TextButton(
                  onPressed: model.searchMusic,
                  child: const UiText('Try again'),
                ),
              )
            else if (model.needsMusicQuery)
              const UiText('Search Audius by song, artist, or genre.')
            else if (results.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 12),
                child: UiText(
                  'Try a different search or pick another category.',
                ),
              ),
            for (final item in results)
              MediaRow(
                item: item,
                onTap: () {
                  model.rememberQuery();
                  FocusScope.of(context).unfocus();
                  MediaDetail.open(context, item, model.catalog);
                },
              ),
          ],
        ],
      );
    },
  );
}

class _BrowseGrid extends StatelessWidget {
  const _BrowseGrid({required this.onSelect, required this.filters});

  final Iterable<SearchFilter> filters;

  final ValueChanged<SearchFilter> onSelect;

  static const _icons = {
    SearchFilter.music: Icons.music_note,
    SearchFilter.podcasts: Icons.podcasts,
    SearchFilter.artists: Icons.mic_none,
    SearchFilter.albums: Icons.album_outlined,
    SearchFilter.playlists: Icons.queue_music,
    SearchFilter.profiles: Icons.people_outline,
    SearchFilter.charts: Icons.bar_chart,
  };

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final colors = Theme.of(context).colorScheme;
      const gap = 10.0;
      final scaledText = MediaQuery.textScalerOf(context).scale(16);
      final columns = (constraints.maxWidth / (130 + scaledText * 2))
          .floor()
          .clamp(1, 3);
      final width = (constraints.maxWidth - (columns - 1) * gap) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final filter in filters)
            SizedBox(
              width: width,
              child: Card(
                margin: EdgeInsets.zero,
                elevation: 0,
                color: colors.surfaceContainer,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onSelect(filter),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(_icons[filter], color: colors.primary),
                        const SizedBox(height: 10),
                        Text(
                          context.ui(filter.label),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}

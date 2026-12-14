import '../../widgets/app_loading.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../localization/ui_strings.dart';

import 'destination_title.dart';

import '../../domain/catalog/catalog.dart';
import 'media_detail.dart';
import 'media_widgets.dart';

/// Renders live RSS discovery, including loading, retry, a featured episode and shows.
class ListenPage extends StatelessWidget {
  const ListenPage({
    super.key,
    required this.catalog,
    this.loading = false,
    this.onRetry,
  });

  final Catalog catalog;
  final bool loading;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final music = catalog.search('', kind: MediaKind.song);
    final podcasts = catalog.search('', kind: MediaKind.episode);
    final featured =
        podcasts.where((item) => item.audioUrl != null).firstOrNull ??
        podcasts.lastOrNull;
    final latest = podcasts
        .where((item) => item.id != featured?.id)
        .take(16)
        .toList();
    final shows = catalog.search('', kind: MediaKind.podcast);

    return ListView(
      key: const PageStorageKey('listen-scroll'),
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
      children: [
        const DestinationTitle('Listen'),
        const SizedBox(height: 10),
        if (loading)
          const AppLoading(label: 'Loading podcast episodes')
        else if (onRetry != null) ...[
          const UiText(
            'Couldn’t load the podcasts. Check your connection and retry.',
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton(
              onPressed: onRetry,
              child: const UiText('Retry feed'),
            ),
          ),
        ] else if (featured == null)
          const UiText('No playable episodes are available.'),
        const SizedBox(height: 8),
        if (featured != null) ...[
          _FeaturedCard(
            item: featured,
            onTap: () => MediaDetail.open(context, featured, catalog),
          ),
          const SizedBox(height: 24),
        ],
        _ListenSection(title: 'Music', items: music, catalog: catalog),
        _ListenSection(
          title: 'Latest episodes',
          items: latest,
          catalog: catalog,
        ),
        const SizedBox(height: 20),
        _ListenSection(title: 'Shows', items: shows, catalog: catalog),
      ],
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({required this.item, required this.onTap});

  final MediaItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const darkTeal = Color(0xFF193C36);
    return Semantics(
      button: true,
      child: Material(
        color: darkTeal,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 224),
                child: AspectRatio(
                  aspectRatio: 2,
                  child: MediaCover(item: item),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 15, 16, 18),
                child: Row(
                  children: [
                    Expanded(
                      child: DefaultTextStyle(
                        style: const TextStyle(
                          fontFamily: 'Urbanist',
                          color: Colors.white,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const UiText(
                              'Featured podcast',
                              style: TextStyle(
                                color: Color(0xFFC9DED5),
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              item.title,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.audioUrl != null
                                  ? context.ui(
                                      kIsWeb ? 'Open player' : 'Play episode',
                                    )
                                  : item.creator,
                              style: const TextStyle(fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      item.audioUrl != null
                          ? Icons.play_circle_fill
                          : Icons.arrow_forward,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ListenSection extends StatelessWidget {
  const _ListenSection({
    required this.title,
    required this.items,
    required this.catalog,
  });

  final String title;
  final List<MediaItem> items;
  final Catalog catalog;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.ui(title),
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        for (final item in items)
          MediaRow(
            item: item,
            onTap: () => MediaDetail.open(context, item, catalog),
          ),
      ],
    );
  }
}

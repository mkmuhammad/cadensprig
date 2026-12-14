import '../../widgets/app_loading.dart';

import 'package:flutter/material.dart';

import '../../domain/catalog/catalog.dart';
import '../../domain/library/listening_history_repository.dart';
import '../../localization/ui_strings.dart';
import '../listening/media_detail.dart';
import '../listening/media_widgets.dart';
import '../preferences/settings_page.dart';

/// Shows recently played audio and refreshes the list on return from the player.
class ListeningHistoryPage extends StatefulWidget {
  const ListeningHistoryPage({
    super.key,
    required this.repository,
    required this.catalog,
  });

  final ListeningHistoryRepository repository;
  final Catalog catalog;

  @override
  State<ListeningHistoryPage> createState() => _ListeningHistoryPageState();
}

class _ListeningHistoryPageState extends State<ListeningHistoryPage> {
  late Future<List<MediaItem>> _history = widget.repository.read();

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _history,
    builder: (context, snapshot) {
      final entries = snapshot.data ?? const <MediaItem>[];
      return SettingsPage(
        title: 'Listening history',
        children: [
          if (snapshot.connectionState != ConnectionState.done)
            const AppLoading(label: 'Loading listening history')
          else if (snapshot.hasError)
            TextButton(
              onPressed: () =>
                  setState(() => _history = widget.repository.read()),
              child: const UiText('Try again'),
            )
          else if (entries.isEmpty)
            const UiText('Episodes and tracks you play will appear here.')
          else
            for (final item in entries)
              MediaRow(
                item: item,
                onTap: () async {
                  await MediaDetail.open(context, item, widget.catalog);
                  if (mounted)
                    setState(() => _history = widget.repository.read());
                },
              ),
        ],
      );
    },
  );
}

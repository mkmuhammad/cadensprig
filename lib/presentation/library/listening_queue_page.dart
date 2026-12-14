import 'package:flutter/material.dart';

import '../../localization/ui_strings.dart';

import '../../domain/catalog/catalog.dart';
import '../listening/media_detail.dart';
import '../listening/media_widgets.dart';
import 'library_scope.dart';

/// Displays the device queue and supports selecting, removing and reordering entries.
class ListeningQueuePage extends StatelessWidget {
  const ListeningQueuePage({super.key, required this.catalog});

  final Catalog catalog;

  static void open(BuildContext context, Catalog catalog) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ListeningQueuePage(catalog: catalog),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final library = LibraryScope.of(context);
    final items = library.queue
        .map((id) => library.find(catalog, id))
        .nonNulls
        .toList();
    return Scaffold(
      appBar: AppBar(title: const UiText('Queue')),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (items.isEmpty)
                  const UiText('Add a song or episode from its detail page.'),
                if (library.failed)
                  const UiText('Couldn’t update the queue. Try again.'),
                for (final (index, item) in items.indexed)
                  Row(
                    children: [
                      Expanded(
                        child: MediaRow(
                          item: item,
                          onTap: () => MediaDetail.open(context, item, catalog),
                        ),
                      ),
                      PopupMenuButton<_QueueAction>(
                        tooltip: context
                            .ui('Queue actions for {title}')
                            .replaceAll('{title}', item.title),
                        enabled: !library.busy,
                        itemBuilder: (_) => [
                          if (index > 0)
                            const PopupMenuItem(
                              value: _QueueAction.moveUp,
                              child: UiText('Move up'),
                            ),
                          const PopupMenuItem(
                            value: _QueueAction.remove,
                            child: UiText('Remove from queue'),
                          ),
                        ],
                        onSelected: (action) => switch (action) {
                          _QueueAction.moveUp => library.moveUpInQueue(item.id),
                          _QueueAction.remove => library.removeFromQueue(
                            item.id,
                          ),
                        },
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum _QueueAction { moveUp, remove }

import 'package:flutter/material.dart';

import '../../localization/ui_strings.dart';

import '../../domain/catalog/catalog.dart';
import '../listening/media_detail.dart';
import '../listening/media_widgets.dart';
import 'library_model.dart';
import 'library_scope.dart';

/// Prompts for a playlist name and validates it using the current library.
Future<String?> askForPlaylistName(BuildContext context, LibraryModel library) {
  final form = GlobalKey<FormState>();
  var name = '';
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: const UiText('New playlist'),
      content: Form(
        key: form,
        child: TextFormField(
          autofocus: true,
          maxLength: 60,
          decoration: InputDecoration(labelText: context.ui('Playlist name')),
          autovalidateMode: AutovalidateMode.onUserInteraction,
          onChanged: (value) => name = value,
          validator: (value) {
            final error = library.playlistNameError(value ?? '');
            return error == null ? null : context.ui(error);
          },
          onFieldSubmitted: (_) {
            if (form.currentState!.validate()) Navigator.pop(context, name);
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const UiText('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (form.currentState!.validate()) Navigator.pop(context, name);
          },
          child: const UiText('Create'),
        ),
      ],
    ),
  );
}

/// Lets the listener add audio to an existing playlist or create one for the item.
Future<void> addMediaToPlaylist(
  BuildContext context,
  LibraryModel library,
  MediaItem item,
) async {
  if (library.playlists.isEmpty) {
    final name = await askForPlaylistName(context, library);
    if (name != null && context.mounted) {
      await library.createPlaylist(name, mediaId: item.id, item: item);
    }
    return;
  }

  final name = await showDialog<String>(
    context: context,
    builder: (context) => SimpleDialog(
      title: const UiText('Add to playlist'),
      children: [
        for (final playlist in library.playlists)
          SimpleDialogOption(
            onPressed: playlist.mediaIds.contains(item.id)
                ? null
                : () => Navigator.pop(context, playlist.name),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                playlist.mediaIds.contains(item.id)
                    ? '${playlist.name} · ${context.ui('Already added')}'
                    : playlist.name,
              ),
            ),
          ),
      ],
    ),
  );
  if (name == null || !context.mounted) return;
  await library.addToPlaylist(name, item.id, item: item);
  if (context.mounted && !library.failed) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.ui('Added to {name}').replaceAll('{name}', name)),
      ),
    );
  }
}

/// Displays a local playlist and resolves items against the catalog and stored metadata.
class PlaylistPage extends StatelessWidget {
  const PlaylistPage({super.key, required this.name, required this.catalog});

  final String name;
  final Catalog catalog;

  @override
  Widget build(BuildContext context) {
    final library = LibraryScope.of(context);
    final playlist = library.playlists
        .where((playlist) => playlist.name == name)
        .firstOrNull;
    final items =
        playlist?.mediaIds
            .map((id) => library.find(catalog, id))
            .nonNulls
            .toList() ??
        [];
    return Scaffold(
      appBar: AppBar(title: Text(name)),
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
                  const UiText(
                    'Add songs and episodes from their detail pages.',
                  ),
                if (library.failed)
                  const UiText('Couldn’t update this playlist. Try again.'),
                for (final item in items)
                  Row(
                    children: [
                      Expanded(
                        child: MediaRow(
                          item: item,
                          onTap: () => MediaDetail.open(context, item, catalog),
                        ),
                      ),
                      IconButton(
                        tooltip: context
                            .ui('Remove {title} from playlist')
                            .replaceAll('{title}', item.title),
                        onPressed: library.busy
                            ? null
                            : () => library.removeFromPlaylist(name, item.id),
                        icon: const Icon(Icons.remove_circle_outline),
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

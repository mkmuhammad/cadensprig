import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/library/library_repository.dart';
import 'audio_entry_codec.dart';

/// Stores saved IDs, queue order, playlists and playable metadata as one snapshot.
/// The initial read also understands the older saved-ID list.
class PreferencesLibraryRepository implements LibraryRepository {
  static const _key = 'tunecast.library';
  static const _previousKey = 'tunecast.savedMedia';

  @override
  Future<LibrarySnapshot> read() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_key);
    if (data == null) {
      return LibrarySnapshot(saved: prefs.getStringList(_previousKey) ?? []);
    }
    final decoded = jsonDecode(data) as Map<String, dynamic>;
    return LibrarySnapshot(
      saved: (decoded['saved'] as List).cast<String>(),
      audioEntries: {
        for (final entry in decoded['audioEntries'] as List? ?? const [])
          if (decodeAudioEntry(entry) case final item?) item.id: item,
      },
      queue: (decoded['queue'] as List? ?? []).cast<String>(),
      playlists: [
        for (final playlist in decoded['playlists'] as List)
          LocalPlaylist(
            name: playlist['name'] as String,
            mediaIds: (playlist['mediaIds'] as List).cast<String>(),
          ),
      ],
    );
  }

  @override
  Future<void> write(LibrarySnapshot snapshot) async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonEncode({
      'saved': snapshot.saved,
      'queue': snapshot.queue,
      'audioEntries': snapshot.audioEntries.values
          .map(encodeAudioEntry)
          .toList(),
      'playlists': [
        for (final playlist in snapshot.playlists)
          {'name': playlist.name, 'mediaIds': playlist.mediaIds},
      ],
    });
    if (!await prefs.setString(_key, data)) {
      throw StateError('Could not update the library');
    }
  }
}

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/catalog/catalog.dart';
import '../../domain/library/listening_history_repository.dart';
import 'audio_entry_codec.dart';

/// Stores up to 100 played items, newest first, with one entry per media ID.
/// Writes run in order so overlapping playback events preserve existing history.
class PreferencesListeningHistoryRepository
    implements ListeningHistoryRepository {
  static const _key = 'tunecast.listeningHistory';
  static const _limit = 100;
  Future<void> _pending = Future.value();

  @override
  Future<List<MediaItem>> read() async {
    await _pending;
    return _read(await SharedPreferences.getInstance());
  }

  List<MediaItem> _read(SharedPreferences preferences) {
    return [
      for (final entry in preferences.getStringList(_key) ?? const <String>[])
        if (_decode(entry) case final item?) item,
    ];
  }

  @override
  Future<void> record(MediaItem item) {
    final write = _pending.then((_) async {
      final preferences = await SharedPreferences.getInstance();
      final entries = [
        item,
        ..._read(preferences).where((entry) => entry.id != item.id),
      ];
      final saved = await preferences.setStringList(_key, [
        for (final entry in entries.take(_limit))
          jsonEncode(encodeAudioEntry(entry)),
      ]);
      if (!saved) throw StateError('Could not write listening history');
    });
    _pending = write.then<void>(
      (_) {},
      onError: (Object error, StackTrace stack) {},
    );
    return write;
  }

  MediaItem? _decode(String entry) {
    try {
      return decodeAudioEntry(jsonDecode(entry));
    } on FormatException {
      return null;
    }
  }
}

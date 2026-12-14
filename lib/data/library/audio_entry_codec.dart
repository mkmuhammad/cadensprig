import '../../domain/catalog/catalog.dart';

/// Serializes the metadata needed to reopen an episode or song from local storage.
Map<String, Object?> encodeAudioEntry(MediaItem entry) => {
  'id': entry.id,
  'kind': entry.kind.name,
  'title': entry.title,
  'creator': entry.creator,
  'audio': entry.audioUrl?.toString(),
  'artwork': entry.artworkUrl?.toString(),
  'description': entry.description,
  'genre': entry.genre,
};

/// Restores a playable entry and skips unsupported or incomplete records.
MediaItem? decodeAudioEntry(Object? data) {
  if (data is! Map) return null;
  final id = data['id'];
  final title = data['title'];
  final creator = data['creator'];
  final rawAudio = data['audio'];
  if (id is! String ||
      title is! String ||
      creator is! String ||
      rawAudio is! String) {
    return null;
  }
  final audio = Uri.tryParse(rawAudio);
  if (audio == null ||
      !(audio.isScheme('https') || audio.isScheme('http')) ||
      audio.host.isEmpty)
    return null;
  final kind = switch (data['kind']) {
    'song' => MediaKind.song,
    'episode' => MediaKind.episode,
    _ => null,
  };
  if (kind == null) return null;
  final artwork = data['artwork'];
  final description = data['description'];
  final genre = data['genre'];
  return MediaItem(
    id: id,
    kind: kind,
    title: title,
    creator: creator,
    artwork: '',
    artworkUrl: artwork is String ? Uri.tryParse(artwork) : null,
    audioUrl: audio,
    description: description is String ? description : '',
    genre: genre is String ? genre : null,
  );
}

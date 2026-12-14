import 'package:dio/dio.dart';

import '../../domain/catalog/catalog.dart';
import '../../domain/music/music_repository.dart';

/// Searches the public Audius catalog and maps eligible songs to full-stream URLs.
class AudiusMusicRepository implements MusicRepository {
  AudiusMusicRepository(this._client);

  final Dio _client;
  static const _host = 'api.audius.co';

  @override
  Future<List<MediaItem>> search(String query) async {
    final url = Uri.https(_host, '/v1/tracks/search', {
      'query': query,
      'limit': '25',
    });
    final response = await _client.getUri<Map<String, dynamic>>(url);
    final tracks = response.data?['data'];
    if (tracks is! List) throw const FormatException('Invalid Audius response');
    return [
      for (final track in tracks.whereType<Map<String, dynamic>>())
        if (_item(track) case final item?) item,
    ];
  }

  /// Rejects gated, unlisted, marked explicit or otherwise unavailable results.
  MediaItem? _item(Map<String, dynamic> track) {
    final id = track['id'];
    final title = track['title'];
    final access = track['access'];
    final advisory = track['parental_warning_type']?.toString().toLowerCase();
    if (id is! String ||
        !RegExp(r'^[a-zA-Z0-9]+$').hasMatch(id) ||
        title is! String ||
        title.trim().isEmpty ||
        track['is_streamable'] != true ||
        track['is_stream_gated'] == true ||
        track['is_unlisted'] == true ||
        track['is_explicit'] == true ||
        (advisory != null &&
            !{'', 'none', 'clean', 'notexplicit'}.contains(advisory)) ||
        (access is Map && access['stream'] == false)) {
      return null;
    }
    final artist = track['user'];
    final artwork = track['artwork'];
    final image = artwork is Map ? artwork['480x480'] : null;
    final artworkUrl = image is String ? Uri.tryParse(image) : null;
    return MediaItem(
      id: 'audius:$id',
      kind: MediaKind.song,
      title: title,
      creator: artist is Map ? artist['name']?.toString() ?? '' : '',
      artwork: '',
      artworkUrl: artworkUrl?.isScheme('https') == true ? artworkUrl : null,
      description: '',
      genre: track['genre']?.toString(),
      audioUrl: Uri.https(_host, '/v1/tracks/$id/stream'),
    );
  }
}

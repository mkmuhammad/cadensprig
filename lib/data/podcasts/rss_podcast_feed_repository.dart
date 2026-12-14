import 'package:dio/dio.dart';
import 'package:xml/xml.dart';

import '../../domain/podcasts/podcast_feed.dart';

/// Fetches RSS with Dio and resolves relative enclosure links against the final URL.
class RssPodcastFeedRepository implements PodcastFeedRepository {
  RssPodcastFeedRepository(this._client);

  final Dio _client;

  @override
  Future<PodcastFeed> load(Uri feedUrl) async {
    final response = await _client.getUri<String>(
      feedUrl,
      options: Options(responseType: ResponseType.plain),
    );
    return parsePodcastFeed(response.data ?? '', response.realUri);
  }
}

/// Extracts unique HTTPS audio enclosures and optional show or episode artwork.
PodcastFeed parsePodcastFeed(String body, Uri feedUrl) {
  final channel = XmlDocument.parse(body).rootElement.getElement('channel');
  if (channel == null) throw const FormatException('Expected an RSS channel');

  final seen = <Uri>{};
  final artwork = _artwork(channel, feedUrl);
  final episodes = <PodcastEpisode>[];
  for (final item in channel.findElements('item')) {
    final title = item.getElement('title')?.innerText.trim();
    if (title == null || title.isEmpty) continue;

    for (final enclosure in item.findElements('enclosure')) {
      final path = enclosure.getAttribute('url')?.trim() ?? '';
      if (path.isEmpty) continue;
      final audioUrl = feedUrl.resolveUri(Uri.tryParse(path) ?? Uri());
      final mimeType = enclosure.getAttribute('type')?.toLowerCase().trim();
      if (audioUrl == feedUrl ||
          audioUrl.scheme != 'https' ||
          audioUrl.host.isEmpty ||
          audioUrl.userInfo.isNotEmpty ||
          !_isAudio(mimeType, audioUrl.path)) {
        continue;
      }
      if (seen.add(audioUrl)) {
        episodes.add(
          PodcastEpisode(
            title: title,
            audioUrl: audioUrl,
            guid: item.getElement('guid')?.innerText.trim(),
            artwork: _artwork(item, feedUrl),
          ),
        );
      }
      break;
    }
  }

  final title = channel.getElement('title')?.innerText.trim();
  return PodcastFeed(
    title: title == null || title.isEmpty ? 'Podcast episodes' : title,
    episodes: episodes,
    artwork: artwork,
  );
}

Uri? _artwork(XmlElement element, Uri base) {
  for (final image in element.childElements.where(
    (tag) => tag.name.local == 'image',
  )) {
    final raw =
        image.getAttribute('href') ?? image.getElement('url')?.innerText;
    final path = Uri.tryParse(raw?.trim() ?? '');
    if (path == null || path.toString().isEmpty) continue;
    final uri = base.resolveUri(path);
    if (uri.scheme == 'https' && uri.host.isNotEmpty && uri.userInfo.isEmpty)
      return uri;
  }
  return null;
}

bool _isAudio(String? mimeType, String path) {
  if (mimeType?.startsWith('audio/') == true) return true;
  if (mimeType != null &&
      mimeType.isNotEmpty &&
      mimeType != 'application/octet-stream') {
    return false;
  }
  return const [
    '.mp3',
    '.m4a',
    '.aac',
    '.ogg',
    '.wav',
    '.opus',
    '.flac',
  ].any(path.toLowerCase().endsWith);
}

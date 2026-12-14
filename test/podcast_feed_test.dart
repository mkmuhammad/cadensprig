import 'package:flutter_test/flutter_test.dart';
import 'package:podcast_ai/data/podcasts/rss_podcast_feed_repository.dart';

/// Checks parsing and validation of publisher RSS enclosures.
void main() {
  final url = Uri.parse('https://publisher.example/show/feed.xml');

  test('preserves usable episode enclosures and resolves relative URLs', () {
    final feed = parsePodcastFeed('''
      <rss><channel><title>Space &amp; Science</title>
        <item><title><![CDATA[An episode & more]]></title>
          <enclosure url="https://media.example/audio?id=1&amp;size=full" type="audio/mpeg"/>
        </item>
        <item><title>Another episode</title><enclosure url="../recording.M4A"/></item>
        <item><title>Duplicate</title><enclosure url="../recording.M4A"/></item>
      </channel></rss>
    ''', url);

    expect(feed.title, 'Space & Science');
    expect(feed.episodes.map((item) => item.title), [
      'An episode & more',
      'Another episode',
    ]);
    expect(feed.episodes.first.audioUrl.queryParameters['size'], 'full');
    expect(
      feed.episodes.last.audioUrl.toString(),
      'https://publisher.example/recording.M4A',
    );
  });

  test('skips missing, non-audio and insecure enclosures', () {
    final feed = parsePodcastFeed('''
      <rss><channel>
        <item><title>Video</title><enclosure url="/episode.mp4" type="video/mp4"/></item>
        <item><title>Missing URL</title><enclosure type="audio/mpeg"/></item>
        <item><title>Insecure</title><enclosure url="http://publisher.example/file.mp3"/></item>
        <item><title>Unsupported</title><enclosure url="file:///tmp/episode.mp3"/></item>
        <item><title>Credentials</title><enclosure url="https://user:pass@publisher.example/file.mp3"/></item>
        <item><enclosure url="/missing-title.mp3"/></item>
      </channel></rss>
    ''', url);

    expect(feed.episodes, isEmpty);
  });

  test('rejects documents without an RSS channel', () {
    expect(() => parsePodcastFeed('<html/>', url), throwsFormatException);
  });
}

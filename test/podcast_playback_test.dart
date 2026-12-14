import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podcast_ai/domain/podcasts/podcast_feed.dart';
import 'package:podcast_ai/domain/podcasts/podcast_playback.dart';
import 'package:podcast_ai/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _audioUrl = Uri.parse('https://publisher.example/full-episode.mp3');

class _Feed implements PodcastFeedRepository {
  _Feed({this.failFirst = false});

  final bool failFirst;
  int loads = 0;

  @override
  Future<PodcastFeed> load(Uri feedUrl) async {
    loads++;
    if (failFirst && loads == 1) throw StateError('Feed unavailable');
    return PodcastFeed(
      title: 'Space stories',
      episodes: [
        PodcastEpisode(title: 'Inside the station', audioUrl: _audioUrl),
        PodcastEpisode(
          title: 'The next mission',
          audioUrl: Uri.parse('https://publisher.example/second-episode.mp3'),
        ),
      ],
    );
  }
}

class _Playback implements PodcastPlayback {
  final _states = StreamController<PodcastPlaybackState>.broadcast();
  Uri? loadedUrl;
  int plays = 0;
  bool disposed = false;
  Duration? seekPosition;
  bool _playing = false;

  @override
  Stream<PodcastPlaybackState> get states => _states.stream;

  void _emit() => _states.add(
    PodcastPlaybackState(
      duration: const Duration(minutes: 42),
      position: seekPosition ?? Duration.zero,
      playing: _playing,
    ),
  );

  @override
  Future<void> load(Uri audioUrl) async {
    loadedUrl = audioUrl;
    _emit();
  }

  @override
  Future<void> play() async {
    plays++;
    _playing = true;
    _emit();
  }

  @override
  Future<void> pause() async {
    _playing = false;
    _emit();
  }

  @override
  Future<void> seek(Duration position) async {
    seekPosition = position;
    _emit();
  }

  @override
  Future<void> dispose() async {
    disposed = true;
    await _states.close();
  }
}

/// Exercises the player, mini-player, feed retry and persisted history.
void main() {
  testWidgets('a listener can open the RSS episode, play, seek, and pause', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final player = _Playback();
    await tester.pumpWidget(
      MyApp(
        podcastFeedRepository: _Feed(),
        createPodcastPlayback: () => player,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Inside the station'));
    await tester.pumpAndSettle();

    expect(player.loadedUrl, _audioUrl);
    expect(find.text('0:00 / 42:00'), findsOneWidget);
    expect(find.text('Now playing'), findsOneWidget);
    expect(find.text('Related'), findsNothing);
    expect(player.plays, 1);
    expect(find.text('Pause episode'), findsOneWidget);

    await tester.tapAt(tester.getCenter(find.byType(Slider)));
    await tester.pumpAndSettle();
    expect(player.seekPosition!.inMinutes, closeTo(21, 1));
    final midpoint = player.seekPosition!;
    await tester.tap(find.byTooltip('Forward 30 seconds'));
    await tester.pumpAndSettle();
    expect(player.seekPosition, midpoint + const Duration(seconds: 30));
    await tester.tap(find.byTooltip('Back 10 seconds'));
    await tester.pumpAndSettle();
    expect(player.seekPosition, midpoint + const Duration(seconds: 20));
    await tester.tap(find.text('Pause episode'));
    await tester.pumpAndSettle();
    expect(find.text('Play episode'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(player.disposed, isFalse);
    await tester.tap(find.byTooltip('Play episode'));
    await tester.pumpAndSettle();
    expect(player.plays, 2);
    await tester.tap(find.widgetWithText(ListTile, 'Now playing'));
    await tester.pumpAndSettle();
    expect(player.plays, 2);
    expect(find.text('Pause episode'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(player._playing, isTrue);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'the show page leads to a real episode instead of a related-item loop',
    (tester) async {
      SharedPreferences.setMockInitialValues({'tunecast.language': 'french'});
      final player = _Playback();
      await tester.pumpWidget(
        MyApp(
          podcastFeedRepository: _Feed(),
          createPodcastPlayback: () => player,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Finding perspective'), findsNothing);
      final show = find.widgetWithText(ListTile, 'Space stories');
      final list = find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(show, 200, scrollable: list);
      await tester.tap(show);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('The next mission'),
        180,
        scrollable: list,
      );
      await tester.tap(find.text('The next mission'));
      await tester.pumpAndSettle();

      expect(find.text('En cours de lecture'), findsOneWidget);
      expect(
        player.loadedUrl.toString(),
        'https://publisher.example/second-episode.mp3',
      );
      expect(player.plays, 1);
      expect(find.text('Mettre en pause'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('history survives relaunch and opens the stored episode', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final first = _Playback();
    await tester.pumpWidget(
      MyApp(podcastFeedRepository: _Feed(), createPodcastPlayback: () => first),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Inside the station'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();

    final second = _Playback();
    await tester.pumpWidget(
      MyApp(
        podcastFeedRepository: _Feed(failFirst: true),
        createPodcastPlayback: () => second,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Listening history'));
    await tester.pumpAndSettle();
    expect(find.text('Inside the station'), findsOneWidget);
    await tester.tap(find.text('Inside the station'));
    await tester.pumpAndSettle();
    expect(second.loadedUrl, _audioUrl);
    expect(second.plays, 1);
  });

  testWidgets('the public feed can be retried after a network error', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final feed = _Feed(failFirst: true);
    await tester.pumpWidget(MyApp(podcastFeedRepository: feed));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Retry feed'));
    await tester.pumpAndSettle();

    expect(feed.loads, 2);
    expect(find.text('Inside the station'), findsOneWidget);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:podcast_ai/domain/podcasts/podcast_feed.dart';
import 'package:podcast_ai/domain/catalog/catalog.dart';
import 'package:podcast_ai/domain/music/music_repository.dart';
import 'package:podcast_ai/main.dart' as app;
import 'package:podcast_ai/widgets/app_loading.dart';

/// Exercises the installed simulator app with deterministic discovery and the
/// real native audio engine.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('loads the feed, keeps playing across Back and finds music', (
    tester,
  ) async {
    await tester.pumpWidget(
      app.MyApp(
        podcastFeedRepository: _SimulatorFeed(),
        musicRepository: _SimulatorMusic(),
      ),
    );
    await tester.pump();
    expect(find.text('Cadensprig'), findsOneWidget);
    if (find.byType(AppLoading).evaluate().isNotEmpty) {
      expect(find.byType(AppLoading), findsWidgets);
      await binding.takeScreenshot('feed-loading');
    }
    await _waitFor(tester, find.text('Featured podcast'));
    await tester.tap(find.text('Featured podcast'));
    await tester.pump();
    await _waitFor(tester, find.widgetWithText(FilledButton, 'Pause episode'));
    expect(find.byType(Slider), findsOneWidget);
    final firstPosition = tester.widget<Slider>(find.byType(Slider)).value;
    await tester.pageBack();
    await _waitFor(
      tester,
      find.widgetWithText(ListTile, 'Now playing').hitTestable(),
    );
    await Future<void>.delayed(const Duration(seconds: 2));
    await tester.tap(
      find.widgetWithText(ListTile, 'Now playing').hitTestable(),
    );
    await _waitFor(tester, find.byType(Slider));
    expect(
      tester.widget<Slider>(find.byType(Slider)).value,
      greaterThan(firstPosition),
    );
    await tester.tap(
      find.widgetWithText(FilledButton, 'Pause episode').hitTestable(),
    );
    await _waitFor(tester, find.widgetWithText(FilledButton, 'Play episode'));

    await tester.pageBack();
    await tester.pumpAndSettle();
    await _waitFor(tester, find.text('Library'));
    await tester.tap(find.text('Library'));
    await _waitFor(tester, find.text('Listening history'));
    await tester.tap(find.text('Listening history'));
    await _waitFor(
      tester,
      find.descendant(
        of: find.byType(Scaffold).last,
        matching: find.byIcon(Icons.play_circle_outline),
      ),
    );
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Search'));
    await _waitFor(tester, find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'jazz');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await _waitFor(tester, find.textContaining('· Jazz'));
    await binding.takeScreenshot('music-search');
    expect(tester.takeException(), isNull);
  });
}

/// Pumps frames without waiting for indeterminate loading animations to stop.
Future<void> _waitFor(WidgetTester tester, Finder finder) async {
  final until = DateTime.now().add(const Duration(seconds: 45));
  while (DateTime.now().isBefore(until)) {
    await tester.pump(const Duration(milliseconds: 150));
    if (finder.evaluate().isNotEmpty) return;
    await Future<void>.delayed(const Duration(milliseconds: 150));
  }
  expect(finder, findsWidgets);
}

class _SimulatorFeed implements PodcastFeedRepository {
  @override
  Future<PodcastFeed> load(Uri feedUrl) async {
    await Future<void>.delayed(const Duration(seconds: 1));
    return PodcastFeed(
      title: 'Simulator audio check',
      episodes: [
        PodcastEpisode(
          title: 'Public audio test stream',
          audioUrl: Uri.parse('https://api.audius.co/v1/tracks/DX0Xb/stream'),
        ),
      ],
    );
  }
}

class _SimulatorMusic implements MusicRepository {
  @override
  Future<List<MediaItem>> search(String query) async => [
    MediaItem(
      id: 'ios-test:jazz',
      kind: MediaKind.song,
      title: 'Simulator Jazz',
      creator: 'Test recording',
      artwork: '',
      description: '',
      genre: 'Jazz',
      audioUrl: Uri.parse('https://api.audius.co/v1/tracks/DX0Xb/stream'),
    ),
  ];
}

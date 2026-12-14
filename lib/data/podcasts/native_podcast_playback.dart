import 'package:audioplayers/audioplayers.dart';

import '../../domain/podcasts/podcast_playback.dart';

/// Adapts Audioplayers to the playback contract used by the app-owned session.
class NativePodcastPlayback implements PodcastPlayback {
  final _player = AudioPlayer();

  @override
  Stream<PodcastPlaybackState> get states => Stream.multi((sink) {
    var position = Duration.zero;
    Duration? duration;

    void publish() {
      final state = _player.state;
      sink.add(
        PodcastPlaybackState(
          position: position,
          duration: duration,
          playing: state == PlayerState.playing,
          completed: state == PlayerState.completed,
        ),
      );
    }

    final positions = _player.onPositionChanged.listen((value) {
      position = value;
      publish();
    }, onError: sink.addError);
    final durations = _player.onDurationChanged.listen((value) {
      duration = value;
      publish();
    }, onError: sink.addError);
    final states = _player.onPlayerStateChanged.listen(
      (_) => publish(),
      onError: sink.addError,
    );
    sink.onCancel = () async {
      await Future.wait([
        positions.cancel(),
        durations.cancel(),
        states.cancel(),
      ]);
    };
  });

  @override
  Future<void> load(Uri audioUrl) async {
    await _player.setReleaseMode(ReleaseMode.stop);
    await _player.setSource(UrlSource(audioUrl.toString()));
  }

  @override
  Future<void> play() => _player.resume();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> dispose() => _player.dispose();
}

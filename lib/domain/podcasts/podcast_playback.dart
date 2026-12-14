/// An engine snapshot for play, pause, completion and seeking controls.
class PodcastPlaybackState {
  const PodcastPlaybackState({
    this.position = Duration.zero,
    this.duration,
    this.playing = false,
    this.completed = false,
  });

  final Duration position;
  final Duration? duration;
  final bool playing;
  final bool completed;
}

/// Defines the audio engine independently of Flutter widgets and provider APIs.
abstract interface class PodcastPlayback {
  Stream<PodcastPlaybackState> get states;
  Future<void> load(Uri audioUrl);
  Future<void> play();
  Future<void> pause();
  Future<void> seek(Duration position);
  Future<void> dispose();
}

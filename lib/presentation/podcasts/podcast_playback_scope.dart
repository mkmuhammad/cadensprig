import 'package:flutter/widgets.dart';

import 'playback_session.dart';

/// Shares the app-owned playback session with routes and the mini-player.
class PodcastPlaybackScope extends InheritedNotifier<PlaybackSession> {
  const PodcastPlaybackScope({
    super.key,
    required PlaybackSession session,
    required super.child,
  }) : super(notifier: session);

  static PlaybackSession of(BuildContext context, {bool listen = true}) {
    final scope = listen
        ? context.dependOnInheritedWidgetOfExactType<PodcastPlaybackScope>()
        : context.getInheritedWidgetOfExactType<PodcastPlaybackScope>();
    return scope!.notifier!;
  }
}

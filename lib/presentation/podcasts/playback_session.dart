import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/catalog/catalog.dart';
import '../../domain/podcasts/podcast_playback.dart';

/// Owns one audio engine for the app. Routes observe the shared session so Back
/// keeps the active media and position available.
class PlaybackSession extends ChangeNotifier {
  PlaybackSession(this._createPlayback, {this.recordHistory});

  final PodcastPlayback Function() _createPlayback;
  final Future<void> Function(MediaItem)? recordHistory;
  PodcastPlayback? _player;
  StreamSubscription<PodcastPlaybackState>? _subscription;
  Future<void> _pending = Future.value();
  bool _disposed = false;
  bool _autoplay = false;
  MediaItem? _item;
  PodcastPlaybackState _state = const PodcastPlaybackState();
  bool _loading = false;
  bool _failed = false;

  MediaItem? get item => _item;
  PodcastPlaybackState get state => _state;
  bool get loading => _loading;
  bool get failed => _failed;

  void open(MediaItem item, {required bool autoplay}) {
    if (item.audioUrl == null || item.id == _item?.id) return;
    _item = item;
    _autoplay = autoplay;
    retry();
  }

  void retry() {
    final item = _item;
    if (item == null) return;
    _state = const PodcastPlaybackState();
    _loading = true;
    _failed = false;
    notifyListeners();
    unawaited(
      _enqueue(item, () async {
        try {
          final player = _player ??= _createPlayback();
          await _subscription?.cancel();
          await player.pause();
          if (_disposed || _item != item) return;
          var recorded = false;
          _subscription = player.states.listen((state) {
            if (_disposed || _item != item) return;
            if (state.playing && !recorded) {
              recorded = true;
              unawaited(_record(item));
            }
            _state = state;
            notifyListeners();
          }, onError: (Object error, StackTrace stack) => _showError(item));
          await player.load(item.audioUrl!);
          if (!_disposed && _item == item && _autoplay && !_failed) {
            await player.play();
          }
        } finally {
          if (!_disposed && _item == item) {
            _loading = false;
            notifyListeners();
          }
        }
      }),
    );
  }

  Future<void> toggle() async {
    final item = _item;
    if (item == null || _loading || _failed) return;
    await _enqueue(item, () async {
      final player = _player!;
      if (_state.completed) {
        await player.seek(Duration.zero);
        await player.play();
      } else if (_state.playing) {
        await player.pause();
      } else {
        _autoplay = true;
        await player.play();
      }
    });
  }

  Future<void> seek(Duration requested) async {
    final item = _item;
    if (item == null || _loading || _failed) return;
    await _enqueue(item, () async {
      final end = _state.duration ?? requested;
      final target = requested.isNegative
          ? Duration.zero
          : requested > end
          ? end
          : requested;
      await _player!.seek(target);
    });
  }

  Future<void> skip(int seconds) =>
      seek(_state.position + Duration(seconds: seconds));

  /// Serializes engine commands and ignores commands for a superseded selection.
  Future<void> _enqueue(MediaItem item, Future<void> Function() command) {
    return _pending = _pending.then((_) async {
      if (_disposed || _item != item) return;
      try {
        await command();
      } catch (_) {
        _showError(item);
      }
    });
  }

  Future<void> _record(MediaItem item) async {
    try {
      await recordHistory?.call(item);
    } catch (error) {
      debugPrint('Listening history could not be saved: $error');
    }
  }

  void _showError(MediaItem item) {
    if (_disposed || _item != item) return;
    _failed = true;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(
      _pending.whenComplete(() async {
        await _subscription?.cancel();
        await _player?.dispose();
      }),
    );
    super.dispose();
  }
}

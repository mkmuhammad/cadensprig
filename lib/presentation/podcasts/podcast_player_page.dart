import '../../widgets/app_loading.dart';

import 'package:flutter/material.dart';

import '../../localization/ui_strings.dart';

import '../../domain/catalog/catalog.dart';
import 'podcast_playback_scope.dart';

/// Shows artwork, transport controls and library actions for the selected media.
class PodcastPlayerPage extends StatefulWidget {
  const PodcastPlayerPage({super.key, required this.item, this.actions});

  final MediaItem item;
  final Widget? actions;

  @override
  State<PodcastPlayerPage> createState() => _PodcastPlayerPageState();
}

class _PodcastPlayerPageState extends State<PodcastPlayerPage> {
  double? _seekPreview;

  @override
  Widget build(BuildContext context) {
    final session = PodcastPlaybackScope.of(context);
    final _playback = session.state;
    final _loading = session.loading;
    final _failed = session.failed;
    final theme = Theme.of(context);
    final duration = _playback.duration;
    final max = (duration?.inMilliseconds ?? 0).toDouble();
    final selected =
        (_seekPreview ?? _playback.position.inMilliseconds.toDouble()).clamp(
          0.0,
          max,
        );
    final position = _seekPreview == null
        ? _playback.position
        : Duration(milliseconds: selected.round());
    final canSeek = max > 0 && !_loading && !_failed;
    final song = widget.item.kind == MediaKind.song;
    final action = _playback.completed
        ? (song ? 'Replay track' : 'Replay episode')
        : _playback.playing
        ? (song ? 'Pause track' : 'Pause episode')
        : (song ? 'Play track' : 'Play episode');

    return Scaffold(
      appBar: AppBar(title: const UiText('Now playing')),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 250),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: PodcastArtwork(url: widget.item.artworkUrl),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  widget.item.creator,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Semantics(
                  header: true,
                  child: Text(
                    widget.item.title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                if (_loading)
                  AppLoading(label: song ? 'Loading track' : 'Loading episode')
                else if (_failed) ...[
                  const UiText(
                    'Couldn’t load or play the audio. Check your connection and retry.',
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton(
                      onPressed: session.retry,
                      child: const UiText('Retry audio'),
                    ),
                  ),
                ] else ...[
                  if (max > 0)
                    Semantics(
                      label: context.ui(
                        song ? 'Track position' : 'Episode position',
                      ),
                      child: Slider(
                        value: selected,
                        max: max,
                        semanticFormatterCallback: (value) =>
                            _time(Duration(milliseconds: value.round())),
                        onChanged: !canSeek
                            ? null
                            : (value) => setState(() => _seekPreview = value),
                        onChangeEnd: !canSeek
                            ? null
                            : (value) async {
                                await session.seek(
                                  Duration(milliseconds: value.round()),
                                );
                                if (mounted)
                                  setState(() => _seekPreview = null);
                              },
                      ),
                    ),
                  Text(
                    duration == null
                        ? _time(position)
                        : '${_time(position)} / ${_time(duration)}',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      IconButton(
                        tooltip: context.ui('Back 10 seconds'),
                        onPressed: canSeek ? () => session.skip(-10) : null,
                        icon: const Icon(Icons.replay_10),
                      ),
                      FilledButton.icon(
                        onPressed: session.toggle,
                        icon: Icon(
                          _playback.completed
                              ? Icons.replay
                              : _playback.playing
                              ? Icons.pause
                              : Icons.play_arrow,
                        ),
                        label: Text(context.ui(action)),
                      ),
                      IconButton(
                        tooltip: context.ui('Forward 30 seconds'),
                        onPressed: canSeek ? () => session.skip(30) : null,
                        icon: const Icon(Icons.forward_30),
                      ),
                    ],
                  ),
                ],
                if (widget.actions case final actions?) ...[
                  const SizedBox(height: 24),
                  actions,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Loads remote cover art with a themed fallback when artwork is missing or fails.
class PodcastArtwork extends StatelessWidget {
  const PodcastArtwork({super.key, this.url});

  final Uri? url;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final fallback = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.primaryContainer, colors.secondaryContainer],
        ),
      ),
      child: Center(
        child: Icon(Icons.podcasts, size: 44, color: colors.onPrimaryContainer),
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: url == null
          ? fallback
          : Image.network(
              url.toString(),
              fit: BoxFit.cover,
              excludeFromSemantics: true,
              errorBuilder: (context, error, stackTrace) => fallback,
            ),
    );
  }
}

String _time(Duration value) {
  final seconds = value.inSeconds.remainder(60).toString().padLeft(2, '0');
  if (value.inHours == 0) return '${value.inMinutes}:$seconds';
  final minutes = value.inMinutes.remainder(60).toString().padLeft(2, '0');
  return '${value.inHours}:$minutes:$seconds';
}

import 'package:flutter/material.dart';

import '../../localization/ui_strings.dart';

/// Shows a live-region banner above the navigator while preserving its route state.
class OfflineNotice extends StatelessWidget {
  const OfflineNotice({super.key, required this.online, required this.child});

  final Stream<bool> online;
  final Widget child;

  @override
  Widget build(BuildContext context) => StreamBuilder<bool>(
    stream: online,
    builder: (context, snapshot) {
      final offline = snapshot.data == false;
      final colors = Theme.of(context).colorScheme;
      return Column(
        children: [
          if (offline)
            Semantics(
              liveRegion: true,
              child: Material(
                color: colors.errorContainer,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.cloud_off, color: colors.onErrorContainer),
                        const SizedBox(width: 10),
                        Expanded(
                          child: UiText(
                            'You’re offline. Search and streaming need an internet connection.',
                            style: TextStyle(color: colors.onErrorContainer),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          Expanded(child: child),
        ],
      );
    },
  );
}

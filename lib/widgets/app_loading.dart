import 'package:flutter/material.dart';

import '../localization/ui_strings.dart';

/// Describes a pending operation using the current theme and a localized label.
class AppLoading extends StatelessWidget {
  const AppLoading({super.key, required this.label, this.compact = false});

  /// The translation key for the operation the listener is waiting on.
  final String label;

  /// Fits the indicator into existing controls, such as the mini-player.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final text = context.ui(label);
    final indicator = SizedBox.square(
      dimension: compact ? 26 : 34,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.primaryContainer,
          shape: BoxShape.circle,
        ),
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: reducedMotion
              ? Icon(
                  Icons.hourglass_top_rounded,
                  size: 15,
                  color: colors.primary,
                )
              : CircularProgressIndicator(
                  strokeWidth: 2,
                  strokeCap: StrokeCap.round,
                  color: colors.primary,
                  backgroundColor: colors.outlineVariant,
                ),
        ),
      ),
    );
    return Semantics(
      liveRegion: true,
      label: text,
      excludeSemantics: true,
      child: compact
          ? indicator
          : DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surfaceContainer,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    indicator,
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        text,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

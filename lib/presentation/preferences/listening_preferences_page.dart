import 'package:flutter/material.dart';

import '../../localization/ui_strings.dart';

import '../../domain/settings/settings_repository.dart';
import 'settings_model.dart';
import 'settings_page.dart';

/// Displays listening preferences or the downloads availability view.
class ListeningPreferencesPage extends StatelessWidget {
  const ListeningPreferencesPage({
    super.key,
    required this.settings,
    this.showDownloads = false,
  });

  final SettingsModel settings;
  final bool showDownloads;

  static const _qualities = {
    AudioQuality.automatic: 'Automatic',
    AudioQuality.standard: 'Standard',
    AudioQuality.high: 'High',
  };

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: settings,
    builder: (context, _) {
      final preferences = settings.listening;
      final enabled = settings.canEdit;
      final theme = Theme.of(context);
      return SettingsPage(
        title: showDownloads ? 'Downloads & storage' : 'Playback',
        children: [
          if (showDownloads) ...[
            UiText('No downloads', style: theme.textTheme.titleLarge),
            const SizedBox(height: 6),
            const UiText('Offline downloads are not available.'),
            const SizedBox(height: 14),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const UiText('Data saver'),
              value: preferences.dataSaver,
              onChanged: enabled
                  ? (value) => settings.updateListening(
                      preferences.copyWith(dataSaver: value),
                    )
                  : null,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const UiText('Download over Wi-Fi only'),
              value: preferences.wifiDownloadsOnly,
              onChanged: enabled
                  ? (value) => settings.updateListening(
                      preferences.copyWith(wifiDownloadsOnly: value),
                    )
                  : null,
            ),
          ] else ...[
            const UiText('These preferences are saved on this device.'),
            const SizedBox(height: 10),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const UiText('Autoplay'),
              subtitle: const UiText('Continue to the next item in your queue'),
              value: preferences.autoplay,
              onChanged: enabled
                  ? (value) => settings.updateListening(
                      preferences.copyWith(autoplay: value),
                    )
                  : null,
            ),
            const SizedBox(height: 16),
            UiText('Audio quality', style: theme.textTheme.titleLarge),
            RadioGroup<AudioQuality>(
              groupValue: preferences.audioQuality,
              onChanged: (value) {
                if (value != null) {
                  settings.updateListening(
                    preferences.copyWith(audioQuality: value),
                  );
                }
              },
              child: Column(
                children: [
                  for (final quality in _qualities.entries)
                    RadioListTile(
                      value: quality.key,
                      title: Text(context.ui(quality.value)),
                      enabled: enabled,
                    ),
                ],
              ),
            ),
          ],
          if (settings.failed)
            const UiText('Couldn’t load or update listening preferences.'),
          if (settings.canRetryLoad)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: settings.load,
                child: const UiText('Try again'),
              ),
            ),
        ],
      );
    },
  );
}

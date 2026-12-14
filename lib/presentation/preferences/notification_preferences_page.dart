import 'package:flutter/material.dart';

import '../../localization/ui_strings.dart';

import '../../domain/settings/settings_repository.dart';
import 'settings_model.dart';
import 'settings_page.dart';

/// Lets listeners change the stored notification topics and channels.
class NotificationPreferencesPage extends StatelessWidget {
  const NotificationPreferencesPage({super.key, required this.settings});

  final SettingsModel settings;

  static const _topics = {
    NotificationTopic.newMusic: 'New music',
    NotificationTopic.newEpisodes: 'New episodes',
    NotificationTopic.playlistUpdates: 'Playlist updates',
    NotificationTopic.artistUpdates: 'Artist updates',
    NotificationTopic.recommendations: 'Recommendations',
    NotificationTopic.liveEvents: 'Live events',
    NotificationTopic.productNews: 'Product news',
    NotificationTopic.offers: 'Offers',
  };

  static const _channels = {
    NotificationChannel.push: 'Push',
    NotificationChannel.email: 'Email',
  };

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: settings,
    builder: (context, _) => SettingsPage(
      title: 'Notification settings',
      children: [
        const UiText(
          'Preferences are saved on this device. Delivery requires a connected account.',
        ),
        const SizedBox(height: 12),
        if (settings.failed)
          const UiText('Couldn’t load or update notification settings.'),
        if (settings.canRetryLoad)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: settings.load,
              child: const UiText('Try again'),
            ),
          ),
        for (final entry in _topics.entries)
          ExpansionTile(
            key: PageStorageKey(entry.key),
            tilePadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.trailing,
            title: Text(context.ui(entry.value)),
            subtitle: Text(_enabledChannels(context, entry.key)),
            children: [
              for (final channel in _channels.entries)
                CheckboxListTile(
                  title: Text(context.ui(channel.value)),
                  value: settings.notifications.contains((
                    topic: entry.key,
                    channel: channel.key,
                  )),
                  onChanged: !settings.canEdit
                      ? null
                      : (_) => settings.toggleNotification((
                          topic: entry.key,
                          channel: channel.key,
                        )),
                ),
            ],
          ),
      ],
    ),
  );

  String _enabledChannels(BuildContext context, NotificationTopic topic) {
    final enabled = [
      for (final channel in _channels.entries)
        if (settings.notifications.contains((
          topic: topic,
          channel: channel.key,
        )))
          context.ui(channel.value),
    ];
    return enabled.isEmpty ? context.ui('Off') : enabled.join(', ');
  }
}

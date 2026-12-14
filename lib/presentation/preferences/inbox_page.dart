import 'package:flutter/material.dart';

import '../../localization/ui_strings.dart';

import 'notification_preferences_page.dart';
import 'settings_model.dart';
import 'settings_page.dart';

enum _InboxFilter { all, music, podcasts }

/// Presents the local notification inbox and category filters.
class InboxPage extends StatefulWidget {
  const InboxPage({super.key, required this.settings});

  final SettingsModel settings;

  @override
  State<InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends State<InboxPage> {
  _InboxFilter _filter = _InboxFilter.all;

  static const _filters = {
    _InboxFilter.all: 'All',
    _InboxFilter.music: 'Music',
    _InboxFilter.podcasts: 'Podcasts',
  };

  @override
  Widget build(BuildContext context) {
    final empty = switch (_filter) {
      _InboxFilter.all => 'You’re all caught up',
      _InboxFilter.music => 'No music updates',
      _InboxFilter.podcasts => 'No podcast updates',
    };
    return SettingsPage(
      title: 'Notifications',
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final filter in _filters.entries)
              ChoiceChip(
                label: Text(context.ui(filter.value)),
                selected: _filter == filter.key,
                onSelected: (_) => setState(() => _filter = filter.key),
              ),
          ],
        ),
        const SizedBox(height: 26),
        const Align(
          alignment: Alignment.centerLeft,
          child: Icon(Icons.notifications_none, size: 32),
        ),
        const SizedBox(height: 10),
        Semantics(
          liveRegion: true,
          child: Text(
            context.ui(empty),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        const SizedBox(height: 6),
        const UiText('Live updates require a connected account.'),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: () => SettingsPage.open(
              context,
              NotificationPreferencesPage(settings: widget.settings),
            ),
            icon: const Icon(Icons.settings_outlined),
            label: const UiText('Notification settings'),
          ),
        ),
      ],
    );
  }
}

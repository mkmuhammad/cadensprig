import 'package:flutter/material.dart';

import '../../localization/ui_strings.dart';

import '../../domain/settings/settings_repository.dart';
import '../listening/destination_title.dart';
import 'settings_model.dart';
import 'notification_preferences_page.dart';
import 'listening_preferences_page.dart';
import 'settings_page.dart';
import 'language_page.dart';

String _appearanceLabel(Appearance value) => switch (value) {
  Appearance.system => 'Use device setting',
  Appearance.light => 'Light',
  Appearance.dark => 'Dark',
};

/// Provides a guest profile and access to language, appearance and other settings.
class ProfileHub extends StatelessWidget {
  const ProfileHub({super.key, required this.settings});

  final SettingsModel settings;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: settings,
    builder: (context, _) {
      final theme = Theme.of(context);
      return ListView(
        key: const PageStorageKey('profile-scroll'),
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
        children: [
          const DestinationTitle('Profile'),
          const SizedBox(height: 18),
          Card(
            elevation: 0,
            margin: EdgeInsets.zero,
            color: theme.colorScheme.surfaceContainer,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.person_outline, color: theme.colorScheme.primary),
                  const SizedBox(height: 10),
                  UiText(
                    'Browsing as a guest',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  const UiText(
                    'Saved items and playlists stay on this device.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const _SettingsLink(
            icon: Icons.manage_accounts_outlined,
            title: 'Account',
            subtitle: 'Sign-in availability',
            page: SettingsPage(
              title: 'Account',
              children: [
                UiText('You can listen and build a local library as a guest.'),
              ],
            ),
          ),
          _SettingsLink(
            icon: Icons.notifications_none,
            title: 'Notifications',
            subtitle: 'Topics and delivery preferences',
            page: NotificationPreferencesPage(settings: settings),
          ),
          _SettingsLink(
            icon: Icons.headphones_outlined,
            title: 'Playback',
            subtitle: 'Autoplay and audio quality',
            page: ListeningPreferencesPage(settings: settings),
          ),
          _SettingsLink(
            icon: Icons.download_outlined,
            title: 'Downloads & storage',
            subtitle: 'Data saver and Wi-Fi preferences',
            page: ListeningPreferencesPage(
              settings: settings,
              showDownloads: true,
            ),
          ),
          _SettingsLink(
            icon: Icons.contrast_outlined,
            title: 'Appearance',
            subtitle: _appearanceLabel(settings.appearance),
            page: _AppearancePage(settings),
          ),
          _SettingsLink(
            icon: Icons.language,
            title: 'Language',
            subtitle: LanguageScope.of(context).selected.label,
            page: const LanguagePage(),
          ),
          const _SettingsLink(
            icon: Icons.lock_outline,
            title: 'Security',
            subtitle: 'Password, PIN and biometrics',
            page: SettingsPage(
              title: 'Security',
              children: [
                UiText(
                  'Password, PIN and biometric settings require a connected account. This device is using a guest session.',
                ),
              ],
            ),
          ),
          const _SettingsLink(
            icon: Icons.workspace_premium_outlined,
            title: 'Premium',
            subtitle: 'Subscription availability',
            page: _PremiumPage(),
          ),
        ],
      );
    },
  );
}

class _SettingsLink extends StatelessWidget {
  const _SettingsLink({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.page,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget page;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon),
    title: Text(context.ui(title)),
    subtitle: Text(context.ui(subtitle)),
    trailing: const Icon(Icons.chevron_right),
    onTap: () => SettingsPage.open(context, page),
  );
}

class _PremiumPage extends StatelessWidget {
  const _PremiumPage();

  @override
  Widget build(BuildContext context) => const SettingsPage(
    title: 'Premium',
    children: [UiText('Subscriptions and payments are unavailable.')],
  );
}

class _AppearancePage extends StatelessWidget {
  const _AppearancePage(this.settings);

  final SettingsModel settings;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: settings,
    builder: (context, _) => SettingsPage(
      title: 'Appearance',
      children: [
        RadioGroup<Appearance>(
          groupValue: settings.appearance,
          onChanged: (value) {
            if (value != null) settings.setAppearance(value);
          },
          child: Column(
            children: [
              for (final choice in Appearance.values)
                RadioListTile(
                  value: choice,
                  enabled: settings.canEdit,
                  title: Text(context.ui(_appearanceLabel(choice))),
                ),
            ],
          ),
        ),
        if (settings.failed)
          const UiText('Couldn’t load or update your appearance setting.'),
        if (settings.canRetryLoad)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: settings.load,
              child: const UiText('Try again'),
            ),
          ),
      ],
    ),
  );
}

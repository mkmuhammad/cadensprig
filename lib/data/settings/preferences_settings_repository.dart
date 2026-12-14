import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/settings/settings_repository.dart';

/// Stores appearance, notification options and listening preferences on this device.
class PreferencesSettingsRepository implements SettingsRepository {
  static const _appearanceKey = 'tunecast.appearance';
  static const _notificationKey = 'tunecast.notifications';
  static const _listeningKey = 'tunecast.listening';

  @override
  Future<Appearance> readAppearance() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_appearanceKey);
    return Appearance.values
            .where((choice) => choice.name == value)
            .firstOrNull ??
        Appearance.system;
  }

  @override
  Future<void> writeAppearance(Appearance appearance) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString(_appearanceKey, appearance.name)) {
      throw StateError('Could not save appearance');
    }
  }

  @override
  Future<Set<NotificationPreference>> readNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    final selected = (prefs.getStringList(_notificationKey) ?? []).toSet();
    return {
      for (final topic in NotificationTopic.values)
        for (final channel in NotificationChannel.values)
          if (selected.contains('${topic.name}.${channel.name}'))
            (topic: topic, channel: channel),
    };
  }

  @override
  Future<void> writeNotifications(
    Set<NotificationPreference> preferences,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final selected = [
      for (final preference in preferences)
        '${preference.topic.name}.${preference.channel.name}',
    ];
    if (!await prefs.setStringList(_notificationKey, selected)) {
      throw StateError('Could not save notification preferences');
    }
  }

  @override
  Future<ListeningPreferences> readListening() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = prefs.getString(_listeningKey);
    if (encoded == null) return const ListeningPreferences();
    final data = jsonDecode(encoded) as Map<String, dynamic>;
    return ListeningPreferences(
      audioQuality:
          AudioQuality.values
              .where((quality) => quality.name == data['audioQuality'])
              .firstOrNull ??
          AudioQuality.automatic,
      autoplay: data['autoplay'] as bool? ?? false,
      dataSaver: data['dataSaver'] as bool? ?? false,
      wifiDownloadsOnly: data['wifiDownloadsOnly'] as bool? ?? true,
    );
  }

  @override
  Future<void> writeListening(ListeningPreferences preferences) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode({
      'audioQuality': preferences.audioQuality.name,
      'autoplay': preferences.autoplay,
      'dataSaver': preferences.dataSaver,
      'wifiDownloadsOnly': preferences.wifiDownloadsOnly,
    });
    if (!await prefs.setString(_listeningKey, encoded)) {
      throw StateError('Could not save listening preferences');
    }
  }
}

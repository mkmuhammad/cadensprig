/// Controls how the app selects its light or dark theme.
enum Appearance { system, light, dark }

/// Groups the notification topics exposed in local settings.
enum NotificationTopic {
  newMusic,
  newEpisodes,
  playlistUpdates,
  artistUpdates,
  recommendations,
  liveEvents,
  productNews,
  offers,
}

/// Identifies the delivery channels the preference UI can configure.
enum NotificationChannel { push, email }

/// Pairs a notification topic with a delivery channel.
typedef NotificationPreference = ({
  NotificationTopic topic,
  NotificationChannel channel,
});

/// Names the quality choices stored by listening preferences.
enum AudioQuality { automatic, standard, high }

/// Holds the listener’s quality and data-use choices. Actual audio URLs and
/// encoding are supplied by the publisher or music provider.
class ListeningPreferences {
  const ListeningPreferences({
    this.audioQuality = AudioQuality.automatic,
    this.autoplay = false,
    this.dataSaver = false,
    this.wifiDownloadsOnly = true,
  });

  final AudioQuality audioQuality;
  final bool autoplay;
  final bool dataSaver;
  final bool wifiDownloadsOnly;

  ListeningPreferences copyWith({
    AudioQuality? audioQuality,
    bool? autoplay,
    bool? dataSaver,
    bool? wifiDownloadsOnly,
  }) => ListeningPreferences(
    audioQuality: audioQuality ?? this.audioQuality,
    autoplay: autoplay ?? this.autoplay,
    dataSaver: dataSaver ?? this.dataSaver,
    wifiDownloadsOnly: wifiDownloadsOnly ?? this.wifiDownloadsOnly,
  );
}

/// Persists local appearance, notifications and listening options.
abstract interface class SettingsRepository {
  Future<Appearance> readAppearance();

  Future<void> writeAppearance(Appearance appearance);

  Future<Set<NotificationPreference>> readNotifications();

  Future<void> writeNotifications(Set<NotificationPreference> preferences);

  Future<ListeningPreferences> readListening();

  Future<void> writeListening(ListeningPreferences preferences);
}

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/network/network_info.dart';
import 'core/utils/logger.dart';
import 'core/utils/navigator_service.dart';
import 'core/utils/pref_utils.dart';
import 'data/connectivity/internet_monitor.dart';
import 'data/library/preferences_library_repository.dart';
import 'data/library/preferences_listening_history_repository.dart';
import 'data/music/audius_music_repository.dart';
import 'data/podcasts/native_podcast_playback.dart';
import 'data/podcasts/rss_podcast_feed_repository.dart';
import 'data/settings/preferences_language_repository.dart';
import 'data/settings/preferences_settings_repository.dart';
import 'domain/catalog/catalog.dart';
import 'domain/catalog/podcast_catalog.dart';
import 'domain/library/library_repository.dart';
import 'domain/music/music_repository.dart';
import 'domain/podcasts/podcast_feed.dart';
import 'domain/podcasts/podcast_playback.dart';
import 'domain/settings/app_language.dart';
import 'domain/settings/settings_repository.dart';
import 'presentation/library/library_model.dart';
import 'presentation/library/library_scope.dart';
import 'presentation/listening/app_brand.dart';
import 'presentation/listening/listening_shell.dart';
import 'presentation/listening/listening_theme.dart';
import 'presentation/listening/offline_notice.dart';
import 'presentation/podcasts/playback_session.dart';
import 'presentation/podcasts/podcast_playback_scope.dart';
import 'presentation/preferences/language_page.dart';
import 'presentation/preferences/settings_model.dart';

/// A global key to access the state of [ScaffoldMessenger] widget from anywhere
/// in the application.
var globalMessengerKey = GlobalKey<ScaffoldMessengerState>();

/// Starts the Flutter app with the platform connectivity monitor.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  PrefUtils().init();
  Logger.init(kReleaseMode ? LogMode.live : LogMode.debug);
  final internet = InternetMonitor(
    NetworkInfo(),
    Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 4),
        followRedirects: false,
      ),
    ),
  );
  runApp(MyApp(internetStatus: internet.online));
}

/// Wires repository adapters, app-owned models and the root navigation shell.
///
/// The optional dependencies let tests exercise the normal routes with controlled
/// feeds, playback and connectivity. Production uses the adapters below.
class MyApp extends StatefulWidget {
  const MyApp({
    super.key,
    this.libraryRepository,
    this.podcastFeedRepository,
    this.createPodcastPlayback,
    this.catalogOverride,
    this.internetStatus,
    this.musicRepository,
  });

  final LibraryRepository? libraryRepository;
  final PodcastFeedRepository? podcastFeedRepository;
  final PodcastPlayback Function()? createPodcastPlayback;
  final Catalog? catalogOverride;
  final Stream<bool>? internetStatus;
  final MusicRepository? musicRepository;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _emptyCatalog = Catalog(const []);
  final _feedUrl = Uri.parse(
    kIsWeb
        ? 'https://www.nasa.gov/feeds/podcasts/houston-we-have-a-podcast'
        : 'https://feeds.npr.org/510351/podcast.xml',
  );
  late Future<Catalog> _catalog = _loadCatalog();

  /// Resolves the platform feed into the catalog shared by Listen and Search.
  Future<Catalog> _loadCatalog() async {
    final repository =
        widget.podcastFeedRepository ??
        RssPodcastFeedRepository(_podcastClient);
    return catalogFromFeed(_feedUrl, await repository.load(_feedUrl));
  }

  void _reloadCatalog() {
    setState(() {
      _catalog = _loadCatalog();
    });
  }

  final _podcastClient = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 12),
      receiveTimeout: const Duration(seconds: 25),
    ),
  );
  late final _music =
      widget.musicRepository ?? AudiusMusicRepository(_podcastClient);
  late final _library = LibraryModel(
    widget.libraryRepository ?? PreferencesLibraryRepository(),
  )..load();

  final _history = PreferencesListeningHistoryRepository();
  late final _playback = PlaybackSession(
    widget.createPodcastPlayback ?? NativePodcastPlayback.new,
    recordHistory: _history.record,
  );

  late final _settings = SettingsModel(PreferencesSettingsRepository())..load();
  late final _language = LanguageModel(PreferencesLanguageRepository())..load();
  late final _preferences = Listenable.merge([_settings, _language]);

  @override
  void dispose() {
    _playback.dispose();
    _library.dispose();
    _settings.dispose();
    _language.dispose();
    _podcastClient.close(force: true);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _preferences,
      builder: (context, _) => MaterialApp(
        navigatorKey: NavigatorService.navigatorKey,
        debugShowCheckedModeBanner: false,
        theme: listeningTheme(),
        darkTheme: listeningTheme(brightness: Brightness.dark),
        themeMode: switch (_settings.appearance) {
          Appearance.system => ThemeMode.system,
          Appearance.light => ThemeMode.light,
          Appearance.dark => ThemeMode.dark,
        },
        scaffoldMessengerKey: globalMessengerKey,
        locale: _language.selected.code == null
            ? null
            : Locale(_language.selected.code!),
        supportedLocales: [
          for (final language in AppLanguage.values)
            if (language.code case final code?) Locale(code),
        ],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        title: appName,
        builder: (context, child) => PodcastPlaybackScope(
          session: _playback,
          child: LanguageScope(
            model: _language,
            child: LibraryScope(
              model: _library,
              child: widget.internetStatus != null
                  ? OfflineNotice(online: widget.internetStatus!, child: child!)
                  : child!,
            ),
          ),
        ),
        home: widget.catalogOverride != null
            ? ListeningShell(
                catalog: widget.catalogOverride!,
                settings: _settings,
                history: _history,
                music: widget.musicRepository,
              )
            : FutureBuilder<Catalog>(
                future: _catalog,
                builder: (context, snapshot) => ListeningShell(
                  catalog: snapshot.data ?? _emptyCatalog,
                  settings: _settings,
                  history: _history,
                  music: _music,
                  loading: snapshot.connectionState != ConnectionState.done,
                  onRetry: snapshot.hasError ? _reloadCatalog : null,
                ),
              ),
      ),
    );
  }
}

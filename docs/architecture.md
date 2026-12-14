# Architecture and repository guide

## App composition

| Location | Responsibility |
| --- | --- |
| `lib/main.dart` | Starts connectivity monitoring and composes the active app. Owns the root library, settings, language and playback state. |
| `lib/domain/catalog/` | Defines media kinds, IDs, stream URLs, catalog lookup and case-insensitive search. Maps RSS GUIDs to persistent episode IDs. |
| `lib/domain/{library,music,podcasts,settings}/` | Holds handwritten models and contracts for collection storage, music search, feed loading, playback and preferences. |
| `lib/data/{library,settings}/` | Encodes local state through SharedPreferences. Reads earlier saved-item records and tolerates unknown or malformed audio entries. |
| `lib/data/{music,podcasts}/` | Fetches Audius and RSS data with Dio, parses RSS with XML and exposes Audioplayers through the playback contract. |
| `lib/core/network/` and `lib/data/connectivity/` | Read device transport events and check native HTTPS reachability. Browsers rely on transport status. |
| `lib/presentation/listening/` | Renders discovery and the top-level navigation, routes playable media, and displays the brand, theme, mini-player and offline banner. |
| `lib/presentation/{podcasts,search,library,preferences}/` | Owns the player, search, collection and settings workflows. Presentation models coordinate asynchronous work and publish state for widgets. |
| `lib/localization/ui_strings.dart` | Translates interface strings into German, French and Spanish. The supplied key is the English fallback. |
| `lib/widgets/app_loading.dart` | Renders themed progress with a localized live-region label and a static indicator during reduced motion. |

The domain contracts take media and preferences as Dart values. Data adapters implement those contracts. Widgets depend on the catalog and presentation models. The root supplies concrete adapters.

## Listening and discovery

1. The root fetches the configured podcast feed. The RSS adapter keeps unique HTTPS audio enclosures and resolves episode artwork relative to the final feed URL.
2. Listen uses the catalog for featured and recent episodes. Search filters catalog entries immediately. The All and Songs filters also query Audius after the listener pauses typing. Superseded music responses are discarded.
3. Selecting playable audio calls the root-owned `PlaybackSession` and opens the player. The session serializes engine commands and records a history entry when playback begins. The browser asks for a Play tap before starting audio.
4. Closing the full player keeps the engine and current position alive. The mini-player can open the same session or toggle playback. The session is disposed with the root app.
5. The library stores one snapshot per write. Saved items, playlist entries and queue entries share a metadata map. Entries stay resolvable even if a feed or search result later changes. History stores the latest 100 distinct media IDs with enough metadata to play them again.

History is a list of recently played items. The current position exists in the running playback session. The queue supports ordering and manual playback. The current app stores autoplay and quality preferences locally. Offline downloads, live account notifications, sign-in and payments are unavailable in the active app.

## Platform, assets and configuration

| Location | Responsibility |
| --- | --- |
| `assets/brand/cadensprig.png` | Opaque square artwork used by the app header and as the source for platform launcher variants. The mint waveform terminates in a leaf. |
| `assets/fonts/` | The Urbanist font and its font license. Catalog artwork comes from providers. |
| `android/settings.gradle`, `android/build.gradle` and `android/app/build.gradle` | Configure Gradle plugin resolution, Android module settings and Flutter compilation. |
| `android/app/src/main/` | Contains the Android entry activity, manifest, app label, launch theme, density icons and adaptive launcher resources. Debug and profile manifests provide build-specific permissions. |
| `ios/Runner/` | Contains the Flutter app delegate, scene registration, display name, launch storyboards and launcher asset catalog. |
| `ios/Runner.xcodeproj/`, `ios/Runner.xcworkspace/` and `ios/Flutter/` | Supply Xcode targets, Flutter build settings and Swift Package Manager integration for native plugins. |
| `web/index.html` and `web/favicon.png` | Define the browser entry point, tab name and favicon. |
| `pubspec.yaml` and `pubspec.lock` | Declare dependencies, Dart requirements and bundled assets, and pin the resolved Dart dependency graph. |

The Dart package remains `podcast_ai`, the mobile bundle and application ID remain `com.podcastai.app`, and the SharedPreferences prefix remains `tunecast.`. These identifiers preserve installed data and existing imports across the display-name change.

## Source boundaries and tests

The app starts with `ListeningShell`. The public source contains the active listening features and tests.

`test/` covers parsers, search, persistence, settings, accessibility and navigation through the active shell. `test/support/` holds intentional fixtures. `integration_test/ios_listening_test.dart` drives the native app on the simulator and uses an actual HTTPS audio stream. See the [README](../README.md) for run commands.

<div align="center">
  <img src="assets/brand/cadensprig.png" alt="Cadensprig app icon" width="104" />
  <h1>Cadensprig</h1>
  <p>A Flutter player for discovering public podcasts and music, keeping a listening library, and playing audio while you browse.</p>
</div>

## App preview

<p align="center">
  <img src="docs/screenshots/listen.png" alt="Listen dashboard with a featured podcast and recent episodes" width="248" />
  <img src="docs/screenshots/search.png" alt="Search results with the persistent mini-player" width="248" />
  <img src="docs/screenshots/player.png" alt="Episode player with progress, skip controls, and library actions" width="248" />
</p>

The screenshots show the running Flutter interface with sample content.

## Features

| Area | What you can do |
| --- | --- |
| **Listen** | Start a featured podcast episode, browse recent episodes, or open a show to see its episodes. |
| **Search** | Find podcasts in the loaded feed and search public Audius tracks by song, artist, or genre. Filter results to podcasts or songs. |
| **Now playing** | Play, pause, replay, seek, jump back 10 seconds, or jump forward 30 seconds. Use the mini-player to control or reopen the current session after leaving the player. |
| **Library** | Save playable items, follow podcast shows, create playlists, reorder the manual queue, and revisit recently played items. |
| **Settings** | Choose light, dark, or system appearance. Use English, German, French, Spanish, or the device language. |
| **Accessibility** | Use labeled controls and loading announcements. Loading indicators respect the device’s reduced-motion preference. An in-app banner reports loss of connectivity. |

Cadensprig streams publisher-provided episode audio and eligible full-length Audius tracks. Mobile discovery starts with NPR’s [Short Wave](https://www.npr.org/podcasts/510351/short-wave). Web discovery starts with NASA’s [Houston We Have a Podcast](https://www.nasa.gov/podcasts/houston-we-have-a-podcast/). Music search uses the [Audius API](https://docs.audius.co/api/).

Saved media metadata, playlists, queue order, listening history, and preferences are stored on the device. Streaming and live search require an internet connection. The current app supports guest use. Downloads, account sync, push delivery, and subscriptions are unavailable.

## Run locally

```sh
git clone https://github.com/mkmuhammad/cadensprig.git
cd cadensprig
```

Use **Flutter 3.47.1 or later** with **Dart 3.13 or later**. From the repository root, run the following.

```sh
flutter doctor -v
flutter pub get
flutter devices
```

| Platform | Setup and launch |
| --- | --- |
| **iOS** | On macOS, install Xcode and an iOS simulator runtime. Open Simulator with `open -a Simulator`, then run `flutter run -d <ios-simulator-id>`. The Runner targets iOS 15 and later and resolves native plugins through Swift Package Manager. |
| **Android** | Install Android SDK Platform 37 and a Gradle-compatible JDK, such as Java 21. Start an emulator or connect a device, then run `flutter run -d <android-device-id>`. |
| **Web** | With Chrome installed, run `flutter run -d chrome`. |

If Flutter prints `error: closed` while retrieving properties for an Android emulator, check its connection with `adb devices -l`. Once any active Android debug session has ended, restart the emulator or run `adb kill-server` followed by `adb start-server`. Use the simulator ID with `flutter run -d` to select the iOS target explicitly.

For networks that cannot reach Google Maven, Android supports an optional `tunecast.googleMavenMirror` property in `android/local.properties` for a trusted HTTPS mirror.

## Architecture

```mermaid
flowchart TB
    Root["App entry · main.dart"]
    UI["Presentation · Listen, Search, Player, Library"]
    State["State · playback session, search, library, settings"]
    Domain["Domain · media models and repository contracts"]
    Data["Adapters · RSS, Audius, audio engine, preferences"]
    Providers["Sources · podcast feeds, Audius, native audio, device storage"]

    Root --> UI
    Root --> Data
    UI --> State
    State --> Domain
    Data --> Domain
    Data --> Providers

    classDef shell fill:#183b35,stroke:#376a60,color:#f2fbf6
    classDef state fill:#d8ede6,stroke:#569283,color:#152c2a
    classDef external fill:#f4ead8,stroke:#b29361,color:#302619
    class Root,UI shell
    class State,Domain,Data state
    class Providers external
```

- **Domain** defines media models and the contracts for catalogs, playback, and persistence. It uses handwritten Dart models.
- **Data** implements those contracts with RSS parsing and Dio for discovery, Audioplayers for playback, and SharedPreferences for local storage.
- **Presentation** renders the listening shell, search, Library, and settings. The root owns a single playback session so route changes preserve audio and position. Search combines immediate podcast matches with debounced music requests.
- **Composition** in [lib/main.dart](lib/main.dart) wires the production adapters and provides dependency injection for tests.

The [architecture guide](docs/architecture.md) covers state ownership, platform files, and test boundaries. The [development guide](AGENTS.md) covers dependency choices, testing, and commits.

## Test

```sh
flutter test
flutter test -d <ios-simulator-id> integration_test/ios_listening_test.dart
```

The Flutter suite covers catalog parsing, search, local persistence, navigation, and accessibility. The iOS integration test injects deterministic discovery results and plays a real HTTPS stream through the native engine to verify loading, playback through Back, reopening the player, history, and search.

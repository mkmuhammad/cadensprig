# Cadensprig development

## Dependencies and models

- Add or upgrade packages when the change benefits from them. Compare an existing project API, a small handwritten implementation, and a package for the specific job.
- Prefer an established package when it delivers the feature more efficiently or reliably. Reuse its implementation. Prefer project code when the behavior is simple and a dependency would add more overhead than it saves.
- Check current releases and Flutter, Dart, and target-platform compatibility when selecting or upgrading a package. Prefer the latest compatible stable version when practical. Keep `pubspec.lock` with dependency changes.
- Write model classes by hand. Avoid Freezed and similar model generators.

## Implementation and verification

- Work in the smallest independently testable slices. Keep domain data and contracts, adapters, and presentation separate.
- Run relevant unit, widget usability, and other checks for each slice. Prefer an Android emulator or iOS simulator for visual and interaction checks wherever the platform is available. If a native run is blocked, record the blocker and which checks ran in its place.
- Fix failures and rerun the relevant checks before committing or starting the next slice.
- Commit each verified slice with a descriptive message. Omit agent names from commit messages.

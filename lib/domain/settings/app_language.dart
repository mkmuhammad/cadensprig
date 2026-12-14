/// Supported interface languages and the option to follow the device locale.
enum AppLanguage {
  system(null, 'Use device setting'),
  english('en', 'English'),
  german('de', 'Deutsch'),
  french('fr', 'Français'),
  spanish('es', 'Español');

  const AppLanguage(this.code, this.label);

  final String? code;
  final String label;
}

/// Persists the listener’s preferred interface language.
abstract interface class LanguageRepository {
  Future<AppLanguage> read();
  Future<void> write(AppLanguage value);
}

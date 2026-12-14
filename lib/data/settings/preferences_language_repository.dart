import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/settings/app_language.dart';

/// Stores the selected UI language and falls back to the device setting for unknown values.
class PreferencesLanguageRepository implements LanguageRepository {
  static const _key = 'tunecast.language';

  @override
  Future<AppLanguage> read() async {
    final prefs = await SharedPreferences.getInstance();
    final selected = prefs.getString(_key);
    return AppLanguage.values
            .where((value) => value.name == selected)
            .firstOrNull ??
        AppLanguage.system;
  }

  @override
  Future<void> write(AppLanguage value) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString(_key, value.name)) {
      throw StateError('Could not save language');
    }
  }
}

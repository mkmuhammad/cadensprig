import 'package:flutter/material.dart';

import '../../domain/settings/app_language.dart';
import '../../localization/ui_strings.dart';
import 'settings_page.dart';

/// Loads and updates the device’s interface language preference.
class LanguageModel extends ChangeNotifier {
  LanguageModel(this._repository);

  final LanguageRepository _repository;
  AppLanguage _selected = AppLanguage.system;
  bool _busy = false;
  bool _failed = false;
  AppLanguage get selected => _selected;
  bool get busy => _busy;
  bool get failed => _failed;
  bool _disposed = false;

  Future<void> load() => _update(() async {
    _selected = await _repository.read();
  });

  Future<void> select(AppLanguage value) => _update(() async {
    await _repository.write(value);
    _selected = value;
  });

  Future<void> _update(Future<void> Function() change) async {
    if (_busy) return;
    _busy = true;
    _failed = false;
    notifyListeners();
    try {
      await change();
    } catch (_) {
      _failed = true;
    } finally {
      _busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

/// Provides access to the active language model from routed pages.
class LanguageScope extends InheritedNotifier<LanguageModel> {
  const LanguageScope({
    super.key,
    required LanguageModel model,
    required super.child,
  }) : super(notifier: model);

  static LanguageModel of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LanguageScope>()!.notifier!;
}

/// Lets the listener select an app language or follow the device setting.
class LanguagePage extends StatelessWidget {
  const LanguagePage({super.key});

  @override
  Widget build(BuildContext context) {
    final language = LanguageScope.of(context);
    return SettingsPage(
      title: 'Language',
      children: [
        RadioGroup<AppLanguage>(
          groupValue: language.selected,
          onChanged: (value) {
            if (value != null) language.select(value);
          },
          child: Column(
            children: [
              for (final option in AppLanguage.values)
                RadioListTile(
                  value: option,
                  enabled: !language.busy,
                  title: Text(context.ui(option.label)),
                ),
            ],
          ),
        ),
        if (language.failed)
          Text(context.ui('Couldn’t load or save your language setting.')),
      ],
    );
  }
}

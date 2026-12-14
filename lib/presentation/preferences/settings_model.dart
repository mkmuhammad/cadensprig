import 'package:flutter/foundation.dart';

import '../../domain/settings/settings_repository.dart';

/// Loads local preferences and exposes the busy and error state for edits.
class SettingsModel extends ChangeNotifier {
  SettingsModel(this._repository);

  final SettingsRepository _repository;
  Appearance _appearance = Appearance.system;
  ListeningPreferences _listening = const ListeningPreferences();
  Set<NotificationPreference> _notifications = const {};
  bool _ready = false;
  bool _busy = false;
  bool _failed = false;
  bool _disposed = false;

  Appearance get appearance => _appearance;
  ListeningPreferences get listening => _listening;
  Set<NotificationPreference> get notifications => _notifications;
  bool get canEdit => _ready && !_busy;
  bool get canRetryLoad => !_ready && _failed;
  bool get failed => _failed;

  Future<void> load() async {
    if (_ready) return;
    await _update(() async {
      final appearance = await _repository.readAppearance();
      final notifications = await _repository.readNotifications();
      final listening = await _repository.readListening();
      _appearance = appearance;
      _listening = listening;
      _notifications = Set.unmodifiable(notifications);
      _ready = true;
    });
  }

  Future<void> setAppearance(Appearance value) async {
    if (!canEdit || value == _appearance) return;
    await _update(() async {
      await _repository.writeAppearance(value);
      _appearance = value;
    });
  }

  Future<void> toggleNotification(NotificationPreference preference) async {
    if (!canEdit) return;
    await _update(() async {
      final next = Set.of(_notifications);
      if (!next.remove(preference)) next.add(preference);
      await _repository.writeNotifications(next);
      _notifications = Set.unmodifiable(next);
    });
  }

  Future<void> updateListening(ListeningPreferences value) async {
    if (!canEdit) return;
    await _update(() async {
      await _repository.writeListening(value);
      _listening = value;
    });
  }

  Future<void> _update(Future<void> Function() update) async {
    if (_busy) return;
    _busy = true;
    _failed = false;
    notifyListeners();
    try {
      await update();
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

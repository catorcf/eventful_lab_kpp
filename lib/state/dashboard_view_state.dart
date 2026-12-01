import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum EventLayout { grid, list }

class DashboardViewState extends ChangeNotifier {
  static const _layoutKey = 'dashboard_show_event_list';

  final _preferences = SharedPreferencesAsync();
  EventLayout _layout = EventLayout.grid;
  bool _isReady = false;
  bool _isSaving = false;
  bool _disposed = false;
  String? _error;

  EventLayout get layout => _layout;
  bool get isReady => _isReady;
  bool get isSaving => _isSaving;
  String? get error => _error;

  Future<void> restoreLayout() async {
    try {
      final showList = await _preferences.getBool(_layoutKey) ?? false;
      _layout = showList ? EventLayout.list : EventLayout.grid;
    } catch (_) {
      _error = 'Не вдалося відновити вигляд подій.';
    } finally {
      _isReady = true;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> setLayout(EventLayout layout) async {
    if (_disposed || !_isReady || _isSaving || layout == _layout) return;

    final previousLayout = _layout;
    _layout = layout;
    _isSaving = true;
    _error = null;
    notifyListeners();

    try {
      await _preferences.setBool(_layoutKey, layout == EventLayout.list);
    } catch (_) {
      _layout = previousLayout;
      _error = 'Не вдалося зберегти вигляд подій. Спробуйте ще раз.';
    } finally {
      _isSaving = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

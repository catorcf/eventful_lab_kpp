import 'package:flutter/foundation.dart';

import '../data/demo_data.dart';
import '../models/event.dart';

class DashboardDataState extends ChangeNotifier {
  DashboardDataState({Future<DemoData> Function()? loader})
    : _loader = loader ?? loadDemoData;

  final Future<DemoData> Function() _loader;
  var _events = <int, Event>{};
  List<DemoRow> _guests = const [];
  List<DemoRow> _tasks = const [];
  int _nextEventId = 0;
  bool _isLoading = false;
  bool _hasLoaded = false;
  bool _disposed = false;
  String? _error;

  List<MapEntry<int, Event>> get events =>
      _events.entries.toList(growable: false);
  List<DemoRow> get guests => _guests;
  List<DemoRow> get tasks => _tasks;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Event? eventById(int id) => _events[id];

  Future<void> load() async {
    if (_isLoading || _hasLoaded || _disposed) return;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _loader();
      if (_disposed) return;
      for (final event in data.events) {
        _events[_nextEventId++] = event;
      }
      _guests = List.unmodifiable(data.guests);
      _tasks = List.unmodifiable(data.tasks);
      _hasLoaded = true;
    } catch (_) {
      _error = 'Не вдалося завантажити тестові дані.';
    } finally {
      _isLoading = false;
      if (!_disposed) notifyListeners();
    }
  }

  bool createEvent(Event event) {
    if (!_hasLoaded || _disposed) return false;
    _events = {_nextEventId++: event, ..._events};
    notifyListeners();
    return true;
  }

  bool updateEvent(int id, Event event) {
    if (_disposed || !_events.containsKey(id)) return false;
    _events[id] = event;
    notifyListeners();
    return true;
  }

  bool deleteEvent(int id) {
    if (_disposed || _events.remove(id) == null) return false;
    notifyListeners();
    return true;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

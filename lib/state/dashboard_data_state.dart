import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/event.dart';
import '../models/event_list_entry.dart';
import '../models/image_upload.dart';
import '../repositories/event_repository.dart';
import 'storage_error.dart';

class DashboardDataState extends ChangeNotifier {
  DashboardDataState(this._repository);

  final EventRepository _repository;
  late final _eventList = _CloudList(<String, Event>{}, notifyListeners);
  late final _guestList = _CloudList(<EventListEntry>[], notifyListeners);
  late final _taskList = _CloudList(<EventListEntry>[], notifyListeners);
  bool _disposed = false;
  bool _isSaving = false;
  String? _writeError;

  List<MapEntry<String, Event>> get events =>
      _eventList.value.entries.toList(growable: false);
  List<EventListEntry> get guests => _guestList.value;
  List<EventListEntry> get tasks => _taskList.value;
  bool get isLoading => _eventList.loading;
  bool get guestsLoading => _guestList.loading;
  bool get tasksLoading => _taskList.loading;
  String? get error => _eventList.error;
  String? get guestsError => _guestList.error;
  String? get tasksError => _taskList.error;
  bool get isSaving => _isSaving;
  String? get writeError => _writeError;

  Event? eventById(String id) => _eventList.value[id];

  void load() {
    loadEvents();
    loadGuests();
    loadTasks();
  }

  void loadEvents() => _eventList.load(_repository.watchEvents());
  void loadGuests() => _guestList.load(_repository.watchGuests());
  void loadTasks() => _taskList.load(_repository.watchTasks());

  Future<bool> createEvent(Event event, ImageUpload? cover) =>
      _write(() => _repository.create(event, cover));

  Future<bool> updateEvent(String id, Event event, ImageUpload? cover) =>
      _write(() => _repository.update(id, event, cover));

  Future<bool> deleteEvent(String id) => _write(() => _repository.delete(id));

  Future<bool> _write(Future<void> Function() operation) async {
    if (_isSaving || _disposed) return false;
    _isSaving = true;
    _writeError = null;
    notifyListeners();
    try {
      await operation();
      return true;
    } catch (error) {
      _writeError = storageError(error, 'Не вдалося зберегти зміни події.');
      return false;
    } finally {
      _isSaving = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _eventList.dispose();
    _guestList.dispose();
    _taskList.dispose();
    super.dispose();
  }
}

class _CloudList<T> {
  _CloudList(this.value, this.notify);

  final VoidCallback notify;
  T value;
  bool loading = true;
  String? error;
  StreamSubscription<T>? _subscription;

  void load(Stream<T> stream) {
    unawaited(_subscription?.cancel());
    loading = true;
    error = null;
    _subscription = stream.listen(
      (result) {
        value = result;
        loading = false;
        error = null;
        notify();
      },
      onError: (Object failure) {
        loading = false;
        error = storageError(failure, 'Не вдалося завантажити список.');
        notify();
      },
    );
    notify();
  }

  void dispose() => unawaited(_subscription?.cancel());
}

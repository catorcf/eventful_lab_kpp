import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/event.dart';
import '../models/event_list_entry.dart';
import '../models/image_upload.dart';
import 'media_repository.dart';

class EventRepository {
  EventRepository(this._db, String uid, this._media)
    : _owner = _db.collection('users').doc(uid);

  final FirebaseFirestore _db;
  final DocumentReference<Map<String, dynamic>> _owner;
  final MediaRepository _media;

  CollectionReference<Map<String, dynamic>> get _events =>
      _owner.collection('events');

  Stream<Map<String, Event>> watchEvents() =>
      _events.snapshots().map((snapshot) {
        final entries = snapshot.docs
            .map((doc) => MapEntry(doc.id, Event.fromMap(doc.data())))
            .toList();
        entries.sort((first, second) {
          final date = first.value.date.compareTo(second.value.date);
          if (date != 0) return date;
          final time = first.value.time.compareTo(second.value.time);
          return time == 0 ? first.key.compareTo(second.key) : time;
        });
        return Map.fromEntries(entries);
      });

  Stream<List<EventListEntry>> watchGuests() => _watchEntries('guests');
  Stream<List<EventListEntry>> watchTasks() => _watchEntries('tasks');

  Stream<List<EventListEntry>> _watchEntries(String collection) => _owner
      .collection(collection)
      .orderBy('title')
      .snapshots()
      .map(
        (snapshot) => snapshot.docs
            .map((doc) => EventListEntry.fromMap(doc.data()))
            .toList(growable: false),
      );

  Future<void> create(Event event, ImageUpload? cover) async {
    final doc = _events.doc();
    final path = cover == null
        ? null
        : await _media.upload(cover, avatar: false);
    try {
      await doc.set({...event.toFields(), 'coverPath': ?path});
    } catch (_) {
      unawaited(_media.discard(path));
      rethrow;
    }
  }

  Future<void> update(String id, Event event, ImageUpload? cover) async {
    final doc = _events.doc(id);
    if (cover == null) {
      await doc.update(event.toFields());
      return;
    }
    final path = await _media.upload(cover, avatar: false);
    try {
      final previous = await _db.runTransaction((transaction) async {
        final snapshot = await transaction.get(doc);
        transaction.update(doc, {...event.toFields(), 'coverPath': path});
        return snapshot.data()?['coverPath'] as String?;
      });
      unawaited(_media.discard(previous));
    } catch (_) {
      unawaited(_media.discard(path));
      rethrow;
    }
  }

  Future<void> delete(String id) async {
    final doc = _events.doc(id);
    final oldPath = await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(doc);
      transaction.delete(doc);
      return snapshot.data()?['coverPath'] as String?;
    });
    unawaited(_media.discard(oldPath));
  }
}

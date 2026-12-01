import 'package:flutter/material.dart';

import '../models/event.dart';

typedef DemoRow = ({IconData icon, String title, String event, String status});

typedef DemoData = ({
  List<Event> events,
  List<DemoRow> guests,
  List<DemoRow> tasks,
});

Future<DemoData> loadDemoData() async => const (
  events: [
    Event(
      title: 'Summer Music Festival',
      date: '2026-07-15',
      time: '14:00',
      location: 'Central Park Arena',
      coverType: EventCoverType.festival,
    ),
    Event(
      title: 'Startup Pitch Night',
      date: '2026-08-02',
      time: '18:30',
      location: 'Innovation Hub HQ',
      coverType: EventCoverType.conference,
    ),
    Event(
      title: 'Charity Gala Dinner',
      date: '2026-09-12',
      time: '19:00',
      location: 'Grand Plaza Ballroom',
      coverType: EventCoverType.gala,
    ),
    Event(
      title: 'Product Design Workshop',
      date: '2026-10-24',
      time: '10:00',
      location: 'Eventful Studio B',
      coverType: EventCoverType.workshop,
    ),
  ],
  guests: [
    (
      icon: Icons.person_outline,
      title: 'Олена Коваль',
      event: 'Summer Music Festival',
      status: 'Підтверджено',
    ),
    (
      icon: Icons.person_outline,
      title: 'Андрій Мельник',
      event: 'Startup Pitch Night',
      status: 'Очікує відповіді',
    ),
    (
      icon: Icons.person_outline,
      title: 'Ірина Шевченко',
      event: 'Charity Gala Dinner',
      status: 'Підтверджено',
    ),
    (
      icon: Icons.person_outline,
      title: 'Максим Бондар',
      event: 'Product Design Workshop',
      status: 'Відхилено',
    ),
  ],
  tasks: [
    (
      icon: Icons.check_circle_outline,
      title: 'Підтвердити бронювання локації',
      event: 'Summer Music Festival',
      status: 'Виконано',
    ),
    (
      icon: Icons.pending_actions,
      title: 'Узгодити програму виступів',
      event: 'Startup Pitch Night',
      status: 'У роботі',
    ),
    (
      icon: Icons.radio_button_unchecked,
      title: 'Надіслати запрошення',
      event: 'Charity Gala Dinner',
      status: 'Заплановано',
    ),
    (
      icon: Icons.radio_button_unchecked,
      title: 'Підготувати матеріали воркшопу',
      event: 'Product Design Workshop',
      status: 'Заплановано',
    ),
  ],
);

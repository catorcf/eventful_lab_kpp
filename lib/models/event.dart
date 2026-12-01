enum EventCoverType { festival, conference, gala, workshop, general }

class Event {
  const Event({
    required this.title,
    required this.date,
    required this.time,
    required this.location,
    this.coverType = EventCoverType.general,
  });

  final String title;
  final String date;
  final String time;
  final String location;
  final EventCoverType coverType;
}

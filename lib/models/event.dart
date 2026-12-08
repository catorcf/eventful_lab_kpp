enum EventCoverType { festival, conference, gala, workshop, general }

class Event {
  const Event({
    required this.title,
    required this.date,
    required this.time,
    required this.location,
    this.description = '',
    this.coverType = EventCoverType.general,
    this.coverPath,
  });

  factory Event.fromMap(Map<String, dynamic> data) {
    return Event(
      title: data['title'] as String,
      date: data['date'] as String,
      time: data['time'] as String,
      location: data['location'] as String,
      description: data['description'] as String? ?? '',
      coverType:
          EventCoverType.values.asNameMap()[data['coverType']] ??
          EventCoverType.general,
      coverPath: data['coverPath'] as String?,
    );
  }

  final String title;
  final String date;
  final String time;
  final String location;
  final String description;
  final EventCoverType coverType;
  final String? coverPath;

  Map<String, String> toFields() => {
    'title': title,
    'date': date,
    'time': time,
    'location': location,
    'description': description,
    'coverType': coverType.name,
  };
}

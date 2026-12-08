class EventListEntry {
  const EventListEntry({
    required this.title,
    required this.eventId,
    required this.status,
  });

  factory EventListEntry.fromMap(Map<String, dynamic> data) => EventListEntry(
    title: data['title'] as String,
    eventId: data['eventId'] as String,
    status: data['status'] as String,
  );

  final String title;
  final String eventId;
  final String status;
}

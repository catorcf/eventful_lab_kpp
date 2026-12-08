import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/widgets/event_cover.dart';
import '../models/event.dart';
import '../state/dashboard_data_state.dart';
import 'create_event_screen.dart';

class EventDetailsScreen extends StatelessWidget {
  const EventDetailsScreen({super.key, required this.eventId});

  final String eventId;

  void _editEvent(BuildContext context, Event event) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => CreateEventScreen(eventId: eventId, event: event),
      ),
    );
  }

  Future<void> _deleteEvent(BuildContext context, Event event) async {
    final confirmed = await showDialog<bool>(
      context: context,
      useRootNavigator: false,
      builder: (context) => AlertDialog(
        title: const Text('Видалити подію?'),
        content: Text('«${event.title}» буде видалено зі списку подій.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Скасувати'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Видалити'),
          ),
        ],
      ),
    );
    if (!context.mounted || confirmed != true) return;
    final data = context.read<DashboardDataState>();
    final deleted = await data.deleteEvent(eventId);
    if (!context.mounted) return;
    if (deleted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Подію видалено.')));
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(data.writeError ?? 'Не вдалося видалити подію.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final event = context.select(
      (DashboardDataState data) => data.eventById(eventId),
    );
    final saving = context.select((DashboardDataState data) => data.isSaving);
    if (event == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Перегляд події')),
        body: const Center(child: Text('Подію не знайдено.')),
      );
    }
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Перегляд події')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Card(
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 200,
                    child: EventCover(
                      type: event.coverType,
                      path: event.coverPath,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          event.title,
                          style: theme.textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 16),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.calendar_today_outlined),
                          title: const Text('Дата'),
                          subtitle: Text(event.date),
                        ),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.schedule_outlined),
                          title: const Text('Час'),
                          subtitle: Text(event.time),
                        ),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.place_outlined),
                          title: const Text('Локація'),
                          subtitle: Text(event.location),
                        ),
                        if (event.description.isNotEmpty)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.notes_outlined),
                            title: const Text('Опис'),
                            subtitle: Text(event.description),
                          ),
                        if (saving) const LinearProgressIndicator(),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 12,
                          runSpacing: 8,
                          children: [
                            FilledButton.icon(
                              onPressed: saving
                                  ? null
                                  : () => _editEvent(context, event),
                              icon: const Icon(Icons.edit_outlined),
                              label: const Text('Редагувати подію'),
                            ),
                            OutlinedButton.icon(
                              onPressed: saving
                                  ? null
                                  : () => _deleteEvent(context, event),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: theme.colorScheme.error,
                              ),
                              icon: const Icon(Icons.delete_outline),
                              label: const Text('Видалити подію'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

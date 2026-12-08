import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/widgets/load_error.dart';
import '../state/dashboard_data_state.dart';

class GuestsScreen extends StatelessWidget {
  const GuestsScreen({super.key});

  @override
  Widget build(BuildContext context) => const _EventList(guests: true);
}

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context) => const _EventList(guests: false);
}

class _EventList extends StatelessWidget {
  const _EventList({required this.guests});

  final bool guests;

  @override
  Widget build(BuildContext context) {
    final data = context.watch<DashboardDataState>();
    final error = guests ? data.guestsError : data.tasksError;
    if (error != null) {
      return LoadError(
        message: error,
        onRetry: guests ? data.loadGuests : data.loadTasks,
      );
    }
    if (guests ? data.guestsLoading : data.tasksLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final rows = [
      for (final row in guests ? data.guests : data.tasks)
        if (data.eventById(row.eventId) case final event?)
          (row: row, event: event),
    ];
    final theme = Theme.of(context);
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              guests ? 'Гості' : 'Завдання',
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: 24),
            if (rows.isEmpty)
              Text(guests ? 'Гостей поки немає.' : 'Завдань поки немає.'),
            for (final entry in rows)
              Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: theme.colorScheme.primaryContainer,
                    foregroundColor: theme.colorScheme.onPrimaryContainer,
                    child: Icon(
                      guests ? Icons.person_outline : Icons.checklist,
                    ),
                  ),
                  title: Text(entry.row.title),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(entry.event.title),
                      Text(
                        entry.row.status,
                        style: TextStyle(color: theme.colorScheme.primary),
                      ),
                    ],
                  ),
                  isThreeLine: true,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

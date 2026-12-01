import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/demo_data.dart';
import '../state/dashboard_data_state.dart';

class GuestsScreen extends StatelessWidget {
  const GuestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _DemoList(
      title: 'Гості',
      rows: context.watch<DashboardDataState>().guests,
    );
  }
}

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _DemoList(
      title: 'Завдання',
      rows: context.watch<DashboardDataState>().tasks,
    );
  }
}

class _DemoList extends StatelessWidget {
  const _DemoList({required this.title, required this.rows});

  final String title;
  final List<DemoRow> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: ListView.separated(
          padding: const EdgeInsets.all(24),
          itemCount: rows.length + 1,
          separatorBuilder: (context, index) =>
              SizedBox(height: index == 0 ? 24 : 12),
          itemBuilder: (context, index) {
            if (index == 0) {
              return Text(title, style: theme.textTheme.headlineMedium);
            }
            final row = rows[index - 1];
            return Card(
              margin: EdgeInsets.zero,
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: theme.colorScheme.primaryContainer,
                  foregroundColor: theme.colorScheme.onPrimaryContainer,
                  child: Icon(row.icon),
                ),
                title: Text(row.title),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(row.event),
                    Text(
                      row.status,
                      style: TextStyle(color: theme.colorScheme.primary),
                    ),
                  ],
                ),
                isThreeLine: true,
              ),
            );
          },
        ),
      ),
    );
  }
}

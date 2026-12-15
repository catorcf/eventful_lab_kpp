import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_analytics.dart';
import '../core/app_config.dart';
import '../core/widgets/event_card.dart';
import '../core/widgets/load_error.dart';
import '../state/auth_state.dart';
import '../state/dashboard_data_state.dart';
import '../state/dashboard_view_state.dart';
import 'create_event_screen.dart';
import 'event_details_screen.dart';
import 'event_lists_screen.dart';
import 'profile_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const _tabs = [
    (label: 'Events', icon: Icons.event_outlined, analytics: 'Dashboard'),
    (label: 'Guests', icon: Icons.people_outline, analytics: 'Guests'),
    (label: 'Tasks', icon: Icons.checklist, analytics: 'Tasks'),
    (label: 'Settings', icon: Icons.settings_outlined, analytics: 'Profile'),
  ];

  int _selectedIndex = 0;

  void _selectTab(int index) {
    if (_selectedIndex == index) return;
    setState(() => _selectedIndex = index);
    appAnalytics?.logScreenView(screenName: _tabs[index].analytics);
  }

  void _createEvent() {
    Navigator.of(
      context,
    ).push<void>(MaterialPageRoute(builder: (_) => const CreateEventScreen()));
  }

  void _viewEvent(String id) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => EventDetailsScreen(eventId: id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userName = context.select((AuthState auth) {
      final user = auth.user;
      final displayName = user?.displayName;
      return displayName != null && displayName.isNotEmpty
          ? displayName
          : (user?.email ?? 'Користувач');
    });
    final width = MediaQuery.sizeOf(context).width;
    final useBottomNavigation = width < 768;
    final showExtendedRail = width >= 1024;
    final dataStatus = context.select(
      (DashboardDataState data) => (loading: data.isLoading, error: data.error),
    );
    final screen = switch (_selectedIndex) {
      3 => const ProfileScreen(),
      _ when dataStatus.loading => const Center(
        child: CircularProgressIndicator(),
      ),
      _ when dataStatus.error != null => LoadError(
        message: dataStatus.error!,
        onRetry: context.read<DashboardDataState>().loadEvents,
      ),
      0 => _EventsTab(
        userName: userName,
        onCreate: _createEvent,
        onView: _viewEvent,
      ),
      1 => const GuestsScreen(),
      _ => const TasksScreen(),
    };

    if (useBottomNavigation) {
      return Scaffold(
        body: SafeArea(bottom: false, child: screen),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: _selectTab,
          destinations: [
            for (final tab in _tabs)
              NavigationDestination(icon: Icon(tab.icon), label: tab.label),
          ],
        ),
      );
    }

    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: _selectedIndex,
            onDestinationSelected: _selectTab,
            extended: showExtendedRail,
            minExtendedWidth: 176,
            scrollable: true,
            leading: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.auto_awesome, color: Colors.deepPurple),
                  if (showExtendedRail) ...[
                    const SizedBox(width: 8),
                    Text(
                      AppConfig.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ],
              ),
            ),
            destinations: [
              for (final tab in _tabs)
                NavigationRailDestination(
                  icon: Icon(tab.icon),
                  label: Text(tab.label),
                ),
            ],
          ),
          const VerticalDivider(thickness: 1, width: 1),
          Expanded(child: screen),
        ],
      ),
    );
  }
}

class _EventsTab extends StatelessWidget {
  const _EventsTab({
    required this.userName,
    required this.onCreate,
    required this.onView,
  });

  final String userName;
  final VoidCallback onCreate;
  final ValueChanged<String> onView;

  @override
  Widget build(BuildContext context) {
    final events = context.watch<DashboardDataState>().events;
    final view = context.watch<DashboardViewState>();
    if (!view.isReady) {
      return const Center(child: CircularProgressIndicator());
    }

    final isList = view.layout == EventLayout.list;
    final theme = Theme.of(context);
    final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;

    Widget buildCard(BuildContext context, int index) {
      final entry = events[index];
      return EventCard(
        key: ValueKey(entry.key),
        event: entry.value,
        compact: isList,
        onTap: () => onView(entry.key),
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 560;
            final padding = wide ? 32.0 : 16.0;
            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(padding, padding, padding, 24),
                  sliver: SliverToBoxAdapter(
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.end,
                      spacing: 16,
                      runSpacing: 12,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Привіт, $userName!',
                              style: TextStyle(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              'Мої події',
                              style: theme.textTheme.headlineMedium,
                            ),
                          ],
                        ),
                        SegmentedButton<EventLayout>(
                          segments: const [
                            ButtonSegment(
                              value: EventLayout.grid,
                              label: Text('Сітка'),
                              icon: Icon(Icons.grid_view_outlined),
                            ),
                            ButtonSegment(
                              value: EventLayout.list,
                              label: Text('Список'),
                              icon: Icon(Icons.view_list_outlined),
                            ),
                          ],
                          selected: {view.layout},
                          showSelectedIcon: false,
                          onSelectionChanged: view.isSaving
                              ? null
                              : (selection) => view.setLayout(selection.single),
                        ),
                        FilledButton.icon(
                          onPressed: onCreate,
                          icon: const Icon(Icons.add),
                          label: const Text('Створити подію'),
                        ),
                      ],
                    ),
                  ),
                ),
                if (view.error case final error?)
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(padding, 0, padding, 16),
                    sliver: SliverToBoxAdapter(
                      child: Text(
                        error,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ),
                  ),
                if (events.isEmpty)
                  const SliverToBoxAdapter(
                    child: Center(child: Text('Подій поки немає.')),
                  ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(padding, 0, padding, padding),
                  sliver: isList
                      ? SliverList.separated(
                          itemCount: events.length,
                          itemBuilder: buildCard,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                        )
                      : SliverGrid.builder(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: wide ? 2 : 1,
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 16,
                                mainAxisExtent: 156 + 106 * textScale,
                              ),
                          itemCount: events.length,
                          itemBuilder: buildCard,
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers/habit_providers.dart';
import 'goals/goals_page.dart';
import 'habits/habits_page.dart';
import 'settings/settings_page.dart';
import 'statistics/statistics_page.dart';
import 'tags/tags_page.dart';

/// Root shell: hosts each feature page behind a Material 3 navigation bar.
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  int _index = 0;

  static const _pages = [
    HabitsPage(),
    GoalsPage(),
    StatisticsPage(),
    TagsPage(),
    SettingsPage(),
  ];

  @override
  void initState() {
    super.initState();
    // Re-arm the daily reminder notifications on every launch: Android can
    // drop scheduled alarms across app updates, force-stops and reboots, so
    // the schedule is always reconciled with the current habit list.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(habitControllerProvider).syncReminders();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.check_circle_outline),
            selectedIcon: Icon(Icons.check_circle),
            label: 'Habits',
          ),
          NavigationDestination(
            icon: Icon(Icons.outlined_flag),
            selectedIcon: Icon(Icons.flag),
            label: 'Goals',
          ),
          NavigationDestination(
            icon: Icon(Icons.insert_chart_outlined),
            selectedIcon: Icon(Icons.insert_chart),
            label: 'Stats',
          ),
          NavigationDestination(
            icon: Icon(Icons.label_outline),
            selectedIcon: Icon(Icons.label),
            label: 'Tags',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

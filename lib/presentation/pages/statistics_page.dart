// Presentation Layer - Statistics

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_flow/domain/entities.dart';
import 'package:habit_flow/presentation/widgets/habit_stats_card.dart';

class StatisticsPage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text('Statistics')),
      body: _buildStatsContent(context, ref),
    );
  }

  Widget _buildStatsContent(BuildContext context, WidgetRef ref) {
    final habitsAsync = ref.watch(habitsProvider);
    return FutureBuilder(
      future: habitsAsync.when(
        data: (habits) => _buildStats(habits, context, ref),
        loading: () => Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
      ),
      // Add more detailed statistics content here
    );
  }

  Widget _buildStats(List<Habit> habits, BuildContext context, WidgetRef ref) {
    // Implement detailed statistics view with charts and metrics
    return ListView(
      padding: EdgeInsets.all(16),
      children: [
        HabitStatsCard(habit: habits.first),
        HabitStatsCard(habit: habits.last),
        // Add more cards as needed
      ],
    );
  }
}
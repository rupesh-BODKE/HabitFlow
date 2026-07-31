import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/date_utils.dart';
import '../../data/providers/habit_providers.dart';
import '../../domain/entities.dart';
import '../widgets/empty_state.dart';

/// Statistics tab: weekly completion chart and headline numbers.
class StatisticsPage extends ConsumerWidget {
  const StatisticsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitsAsync = ref.watch(habitsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Statistics')),
      body: habitsAsync.when(
        data: (habits) => _StatisticsView(habits: habits),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) =>
            const Center(child: Text('Could not load statistics')),
      ),
    );
  }
}

class _StatisticsView extends StatelessWidget {
  final List<Habit> habits;

  const _StatisticsView({required this.habits});

  @override
  Widget build(BuildContext context) {
    if (habits.isEmpty) {
      return const EmptyState(
        icon: Icons.insert_chart_outlined,
        title: 'Nothing to chart yet',
        message: 'Add a habit and complete it to see your statistics here.',
      );
    }

    final days = lastNDays(7);
    final perDay = days
        .map((d) => habits.where((h) => h.isCompletedOn(d)).length)
        .toList(growable: false);

    final longestStreak =
        habits.fold<int>(0, (m, h) => max(m, h.streakCount));
    final completedToday =
        habits.where((h) => h.isCompletedToday).length;
    final weekCompletions =
        perDay.fold<int>(0, (sum, c) => sum + c);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.7,
          children: [
            _StatCard(
              label: 'Habits',
              value: '${habits.length}',
              icon: Icons.checklist,
            ),
            _StatCard(
              label: 'Done today',
              value: '$completedToday',
              icon: Icons.today,
            ),
            _StatCard(
              label: 'Best streak',
              value: '$longestStreak',
              icon: Icons.local_fire_department,
            ),
            _StatCard(
              label: 'This week',
              value: '$weekCompletions',
              icon: Icons.date_range,
            ),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Completions this week',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 180,
                  child: _CompletionsChart(days: days, perDay: perDay),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CompletionsChart extends StatelessWidget {
  final List<DateTime> days;
  final List<int> perDay;

  const _CompletionsChart({required this.days, required this.perDay});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final maxY = max(1, perDay.reduce(max)).toDouble();

    return BarChart(
      BarChartData(
        minY: 0,
        maxY: maxY,
        alignment: BarChartAlignment.spaceAround,
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        barTouchData: BarTouchData(enabled: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 26,
              getTitlesWidget: (value, meta) {
                final label = value.toInt().toString();
                return SideTitleWidget(
                  axisSide: meta.axisSide,
                  space: 4,
                  child: Text(
                    label,
                    style: Theme.of(context)
                        .textTheme
                        .labelSmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= days.length) {
                  return const SizedBox.shrink();
                }
                return SideTitleWidget(
                  axisSide: meta.axisSide,
                  space: 6,
                  child: Text(
                    formatDay(days[index]),
                    style: Theme.of(context)
                        .textTheme
                        .labelSmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                );
              },
            ),
          ),
        ),
        barGroups: List.generate(
          days.length,
          (i) => BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(
                toY: perDay[i].toDouble(),
                width: 16,
                borderRadius: BorderRadius.circular(4),
                color: scheme.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: scheme.primary, size: 20),
            const Spacer(),
            Text(
              value,
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

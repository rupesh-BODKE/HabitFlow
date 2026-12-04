import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/date_utils.dart';
import '../../data/providers/habit_providers.dart';
import '../../domain/entities.dart';
import '../widgets/empty_state.dart';

/// Time ranges the completions chart can aggregate over.
enum _ChartRange { week, month, year }

/// Statistics tab: completion chart with selectable range and headline numbers.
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

class _StatisticsView extends StatefulWidget {
  final List<Habit> habits;

  const _StatisticsView({required this.habits});

  @override
  State<_StatisticsView> createState() => _StatisticsViewState();
}

class _StatisticsViewState extends State<_StatisticsView> {
  _ChartRange _range = _ChartRange.week;

  /// Completions per bucket for the selected range.
  ({List<String> labels, List<int> values, double barWidth}) _chartData() {
    final habits = widget.habits;
    switch (_range) {
      case _ChartRange.week:
        final days = lastNDays(7);
        return (
          labels: days.map(formatDay).toList(),
          values: [
            for (final d in days)
              habits.where((h) => h.isCompletedOn(d)).length,
          ],
          barWidth: 16,
        );
      case _ChartRange.month:
        final days = lastNDays(30);
        return (
          labels: [
            for (var i = 0; i < days.length; i++)
              if (i % 5 == 0 || i == days.length - 1) formatDay(days[i]) else '',
          ],
          values: [
            for (final d in days)
              habits.where((h) => h.isCompletedOn(d)).length,
          ],
          barWidth: 6,
        );
      case _ChartRange.year:
        final now = DateTime.now();
        final months = List.generate(
          12,
          (i) => DateTime(now.year, now.month - 11 + i, 1),
        );
        return (
          labels: months.map(formatMonth).toList(),
          values: [
            for (final m in months)
              habits
                  .where((h) => h.completionDates
                      .any((c) => c.year == m.year && c.month == m.month))
                  .length,
          ],
          barWidth: 16,
        );
    }
  }

  String get _chartTitle {
    switch (_range) {
      case _ChartRange.week:
        return 'Completions this week';
      case _ChartRange.month:
        return 'Completions last 30 days';
      case _ChartRange.year:
        return 'Completions last 12 months';
    }
  }

  @override
  Widget build(BuildContext context) {
    final habits = widget.habits;
    if (habits.isEmpty) {
      return const EmptyState(
        icon: Icons.insert_chart_outlined,
        title: 'Nothing to chart yet',
        message: 'Add a habit and complete it to see your statistics here.',
      );
    }

    final days = lastNDays(7);
    final weekCompletions = days
        .map((d) => habits.where((h) => h.isCompletedOn(d)).length)
        .fold<int>(0, (sum, c) => sum + c);
    final longestStreak =
        habits.fold<int>(0, (m, h) => max(m, h.streakCount));
    final completedToday =
        habits.where((h) => h.isCompletedToday).length;

    final chart = _chartData();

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
                  _chartTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                SegmentedButton<_ChartRange>(
                  segments: const [
                    ButtonSegment(
                        value: _ChartRange.week, label: Text('Week')),
                    ButtonSegment(
                        value: _ChartRange.month, label: Text('Month')),
                    ButtonSegment(
                        value: _ChartRange.year, label: Text('Year')),
                  ],
                  selected: {_range},
                  showSelectedIcon: false,
                  onSelectionChanged: (selection) =>
                      setState(() => _range = selection.first),
                  style: ButtonStyle(
                    visualDensity: VisualDensity.compact,
                    textStyle: WidgetStatePropertyAll(
                      Theme.of(context).textTheme.labelMedium,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 180,
                  child: _CompletionsChart(
                    labels: chart.labels,
                    values: chart.values,
                    barWidth: chart.barWidth,
                  ),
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
  final List<String> labels;
  final List<int> values;
  final double barWidth;

  const _CompletionsChart({
    required this.labels,
    required this.values,
    this.barWidth = 16,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final maxY = max(1, values.reduce(max)).toDouble();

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
                if (index < 0 || index >= labels.length) {
                  return const SizedBox.shrink();
                }
                return SideTitleWidget(
                  axisSide: meta.axisSide,
                  space: 6,
                  child: Text(
                    labels[index],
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
          values.length,
          (i) => BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(
                toY: values[i].toDouble(),
                width: barWidth,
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
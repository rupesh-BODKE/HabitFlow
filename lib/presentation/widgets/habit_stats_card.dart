// Presentation Layer - Habit Stats Card

import 'package:flutter/material.dart';
import 'package:habit_flow/domain/entities.dart';

class HabitStatsCard extends StatelessWidget {
  final Habit habit;

  const HabitStatsCard({required this.habit});

  @override
  Widget build(BuildContext context) {
    final streakPercentage = habit.streakCount > 0 ? 100 : 0;
    return Card(
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(habit.name, style: Theme.of(context).textTheme.titleLarge),
            SizedBox(height: 8),
            Text('Streak: ${habit.streakCount} days'),
            SizedBox(height: 4),
            LinearProgressIndicator(
              value: habit.streakCount / 30, // Assuming 30-day goal
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).colorScheme.primary),
            ),
            SizedBox(height: 8),
            Text('${(streakPercentage).toStringAsFixed(0)}% towards goal'),
          ],
        ),
      ),
    );
  }
}
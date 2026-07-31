// Presentation Layer - Goals Page

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_flow/domain/entities.dart';
import 'package:habit_flow/domain/use_cases.dart';
import 'package:habit_flow/presentation/widgets/goal_card.dart';

class GoalsPage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goalsAsync = ref.watch(goalsProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text('Goals'),
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            onPressed: () {
              // Open add goal dialog
            },
          )],
      ),
      body: _buildGoalsList(goalsAsync),
    );
  }

  Widget _buildGoalsList(AsyncValue<List<Goal>> goalsAsync) {
    return goalsAsync.when(
      data: (goals) => ListView.builder(
        itemCount: goals.length,
        itemBuilder: (context, index) => GoalCard(goal: goals[index]),
      ),
      loading: () => Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text(error.toString())),
    );
  }
}

// GoalCard widget implementation would go here
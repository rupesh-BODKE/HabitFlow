import 'package:flutter/material.dart';
import 'package:habit_flow/domain/entities.dart';

class GoalCard extends StatelessWidget {
  final Goal goal;

  const GoalCard({required this.goal});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(Icons.achievement),
        title: Text(goal.title),
        subtitle: Text('${goal.targetDays} days • ${goal.calculateProgress()}% complete'),
        trailing: Icon(Icons.arrow_forward_ios),
        onTap: () {
          // Navigate to edit goal details
        },
      ),
    );
  }
}
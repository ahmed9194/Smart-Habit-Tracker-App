import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/habit.dart';
import '../providers/habit_provider.dart';
import '../screens/habit_details_screen.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({super.key, required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HabitProvider>();
    final done = provider.isDone(habit.id!);
    final streak = provider.streak(habit.id!);
    return Card(
      child: ListTile(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => HabitDetailsScreen(habitId: habit.id!))),
        leading: CircleAvatar(
          backgroundColor: habit.category.color.withValues(alpha: 0.18),
          child: Icon(habit.category.icon, color: habit.category.color),
        ),
        title: Text(
          habit.name,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            decoration: done ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text([
          habit.category.label,
          done ? 'Done' : 'Not done',
          if (streak > 0) '$streak day streak',
        ].join(' • ')),
        trailing: Checkbox(
          value: done,
          shape: const CircleBorder(),
          onChanged: (value) => provider.setDone(habit.id!, value ?? false),
        ),
      ),
    );
  }
}

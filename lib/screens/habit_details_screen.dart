import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/habit_provider.dart';
import '../utils/date_utils.dart';
import 'habit_form_screen.dart';

class HabitDetailsScreen extends StatelessWidget {
  const HabitDetailsScreen({super.key, required this.habitId});

  final int habitId;

  Future<void> _confirmDelete(BuildContext context, String name) async {
    final provider = context.read<HabitProvider>();
    final navigator = Navigator.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete habit?'),
        content: Text('"$name" and its history will be removed.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed == true) {
      navigator.pop();
      await provider.delete(habitId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HabitProvider>();
    final matches = provider.habits.where((h) => h.id == habitId);
    // The habit may have just been deleted while this screen is closing.
    if (matches.isEmpty) return const Scaffold();
    final habit = matches.first;
    final done = provider.isDone(habitId);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Habit details'),
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => HabitFormScreen(habit: habit))),
          ),
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(Icons.delete),
            onPressed: () => _confirmDelete(context, habit.name),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: habit.category.color.withValues(alpha: 0.18),
            child: Icon(habit.category.icon,
                size: 36, color: habit.category.color),
          ),
          const SizedBox(height: 12),
          Text(habit.name,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall),
          if (habit.description.isNotEmpty)
            Text(habit.description, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                _row(Icons.category, 'Category', habit.category.label),
                _row(Icons.local_fire_department, 'Current streak',
                    provider.streak(habitId) == 1
                        ? '1 day'
                        : '${provider.streak(habitId)} days'),
                _row(
                    Icons.alarm,
                    'Reminder',
                    habit.reminderMinutes == null
                        ? 'Off'
                        : formatMinutes(habit.reminderMinutes!)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('Last 7 days (tap to change)', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final stat in provider.weeklyStats)
                InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () => provider.setDone(
                      habitId, !provider.isDone(habitId, stat.day), stat.day),
                  child: Column(
                    children: [
                      Text(weekdayNames[stat.day.weekday - 1]),
                      const SizedBox(height: 4),
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: provider.isDone(habitId, stat.day)
                            ? theme.colorScheme.primary
                            : theme.colorScheme.surfaceContainerHighest,
                        child: provider.isDone(habitId, stat.day)
                            ? Icon(Icons.check,
                                color: theme.colorScheme.onPrimary)
                            : Text('${stat.day.day}'),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => provider.setDone(habitId, !done),
            icon: Icon(done ? Icons.undo : Icons.check_circle),
            label: Text(done ? 'Mark as not done' : 'Mark as done'),
          ),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String title, String value) => ListTile(
        leading: Icon(icon),
        title: Text(title),
        trailing: Text(value),
      );
}

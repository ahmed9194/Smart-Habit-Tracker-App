import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/habit_provider.dart';
import '../utils/date_utils.dart';

/// In-app reminder: lists habits whose reminder time has passed.
class ReminderCard extends StatelessWidget {
  const ReminderCard({super.key});

  @override
  Widget build(BuildContext context) {
    final due = context.watch<HabitProvider>().dueReminders;
    if (due.isEmpty) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.tertiaryContainer,
      child: ListTile(
        leading: Icon(Icons.notifications_active,
            color: scheme.onTertiaryContainer),
        title: Text('Reminder: ${due.length} waiting',
            style: TextStyle(
                color: scheme.onTertiaryContainer,
                fontWeight: FontWeight.bold)),
        subtitle: Text(
          due
              .map((h) => '${h.name} (${formatMinutes(h.reminderMinutes!)})')
              .join(', '),
          style: TextStyle(color: scheme.onTertiaryContainer),
        ),
      ),
    );
  }
}

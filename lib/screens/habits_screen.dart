import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/habit_category.dart';
import '../providers/habit_provider.dart';
import '../providers/settings_provider.dart';
import '../utils/date_utils.dart';
import '../widgets/habit_tile.dart';
import '../widgets/progress_card.dart';
import '../widgets/quote_card.dart';
import '../widgets/reminder_card.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HabitProvider>();
    final settings = context.watch<SettingsProvider>();
    final theme = Theme.of(context);

    if (provider.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.error != null) {
      return Center(child: Text(provider.error!));
    }

    final today = provider.today;
    final habits = provider.filteredHabits;
    final hour = provider.now.hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 18
            ? 'Good afternoon'
            : 'Good evening';

    final header = <Widget>[
      Text(
        settings.userName.isEmpty ? greeting : '$greeting, ${settings.userName}',
        style: theme.textTheme.headlineSmall
            ?.copyWith(fontWeight: FontWeight.bold),
      ),
      Text(
        '${weekdayNames[today.weekday - 1]}, ${today.day} ${monthNames[today.month - 1]}',
        style: theme.textTheme.bodyMedium
            ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
      ),
      const SizedBox(height: 12),
      ProgressCard(
        done: provider.doneToday,
        total: provider.habits.length,
        progress: provider.todayProgress,
      ),
      if (settings.showQuote) const QuoteCard(),
      if (settings.remindersEnabled) const ReminderCard(),
      const SizedBox(height: 8),
      TextFormField(
        initialValue: provider.search,
        onChanged: provider.setSearch,
        decoration: const InputDecoration(
          hintText: 'Search habits',
          prefixIcon: Icon(Icons.search),
          isDense: true,
        ),
      ),
      const SizedBox(height: 8),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _chip('All categories', provider.category == null,
                () => provider.setCategory(null)),
            for (final c in HabitCategory.values)
              _chip(c.label, provider.category == c,
                  () => provider.setCategory(c)),
          ],
        ),
      ),
      const SizedBox(height: 4),
      SegmentedButton<StatusFilter>(
        segments: const [
          ButtonSegment(value: StatusFilter.all, label: Text('All')),
          ButtonSegment(value: StatusFilter.pending, label: Text('Not done')),
          ButtonSegment(value: StatusFilter.done, label: Text('Done')),
        ],
        selected: {provider.status},
        onSelectionChanged: (s) => provider.setStatus(s.first),
      ),
      const SizedBox(height: 8),
      if (habits.isEmpty)
        Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            provider.habits.isEmpty
                ? 'No habits yet. Tap "Add habit" to create your first one.'
                : 'No habits match your search or filter.',
            textAlign: TextAlign.center,
          ),
        ),
    ];

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      itemCount: header.length + habits.length,
      itemBuilder: (context, index) {
        if (index < header.length) return header[index];
        final habit = habits[index - header.length];
        return HabitTile(key: ValueKey(habit.id), habit: habit);
      },
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(
          label: Text(label),
          selected: selected,
          onSelected: (_) => onTap(),
        ),
      );
}

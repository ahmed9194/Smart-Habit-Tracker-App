import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/habit_provider.dart';
import '../widgets/category_chart.dart';
import '../widgets/weekly_chart.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HabitProvider>();
    final theme = Theme.of(context);
    final week = provider.weeklyStats;
    final completed = week.fold(0, (sum, s) => sum + s.done);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Statistics',
            style: theme.textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Row(
          children: [
            _metric(context, '${(provider.weeklyRate * 100).round()}%', 'Weekly rate'),
            _metric(context, '$completed', 'Completed'),
            _metric(context, '${provider.bestCurrentStreak}', 'Best streak'),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Last 7 days', style: theme.textTheme.titleMedium),
                const SizedBox(height: 16),
                WeeklyChart(stats: week),
              ],
            ),
          ),
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Habits by category', style: theme.textTheme.titleMedium),
                const SizedBox(height: 16),
                CategoryChart(counts: provider.categoryCounts),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _metric(BuildContext context, String value, String label) {
    final theme = Theme.of(context);
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
          child: Column(
            children: [
              Text(value,
                  style: theme.textTheme.headlineSmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold)),
              Text(label, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

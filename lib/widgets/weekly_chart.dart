import 'package:flutter/material.dart';

import '../providers/habit_provider.dart';
import '../utils/date_utils.dart';

/// Bar chart of the completion percentage of each day.
class WeeklyChart extends StatelessWidget {
  const WeeklyChart({super.key, required this.stats});

  final List<DayStat> stats;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final small = Theme.of(context).textTheme.labelSmall;
    return SizedBox(
      height: 180,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final s in stats)
            Expanded(
              child: Column(
                children: [
                  Text('${(s.ratio * 100).round()}%', style: small),
                  const SizedBox(height: 4),
                  Expanded(
                    child: Container(
                      width: 22,
                      alignment: Alignment.bottomCenter,
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: FractionallySizedBox(
                        heightFactor: s.ratio,
                        widthFactor: 1,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: scheme.primary,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(weekdayNames[s.day.weekday - 1], style: small),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

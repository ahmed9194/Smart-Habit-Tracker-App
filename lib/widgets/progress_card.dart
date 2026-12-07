import 'package:flutter/material.dart';

class ProgressCard extends StatelessWidget {
  const ProgressCard({
    super.key,
    required this.done,
    required this.total,
    required this.progress,
  });

  final int done;
  final int total;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Card(
      color: scheme.primary,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            SizedBox(
              width: 72,
              height: 72,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 8,
                    color: scheme.onPrimary,
                    backgroundColor: scheme.onPrimary.withValues(alpha: 0.25),
                  ),
                  Center(
                    child: Text(
                      '${(progress * 100).round()}%',
                      style: text.titleMedium?.copyWith(
                          color: scheme.onPrimary, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Today's progress",
                      style: text.titleMedium?.copyWith(
                          color: scheme.onPrimary,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(
                    total == 0
                        ? 'Add a habit to get started'
                        : done == total
                            ? 'All $total habits done. Great job!'
                            : '$done of $total habits done',
                    style: text.bodyMedium?.copyWith(color: scheme.onPrimary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

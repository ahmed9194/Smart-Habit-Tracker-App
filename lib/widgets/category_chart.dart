import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/habit_category.dart';

/// Donut chart drawn with CustomPainter, with a legend.
class CategoryChart extends StatelessWidget {
  const CategoryChart({super.key, required this.counts});

  final Map<HabitCategory, int> counts;

  @override
  Widget build(BuildContext context) {
    if (counts.isEmpty) return const Text('No habits yet.');
    final total = counts.values.fold(0, (a, b) => a + b);
    return Row(
      children: [
        SizedBox(
          width: 130,
          height: 130,
          child: CustomPaint(
            painter: _DonutPainter(Map.of(counts)),
            child: Center(
              child: Text('$total\nhabits', textAlign: TextAlign.center),
            ),
          ),
        ),
        const SizedBox(width: 24),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final e in counts.entries)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Icon(Icons.circle, size: 12, color: e.key.color),
                      const SizedBox(width: 8),
                      Text('${e.key.label}: ${e.value}'),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter(this.counts);

  final Map<HabitCategory, int> counts;

  @override
  void paint(Canvas canvas, Size size) {
    final total = counts.values.fold(0, (a, b) => a + b);
    final rect = (Offset.zero & size).deflate(10);
    var start = -math.pi / 2;
    for (final e in counts.entries) {
      final sweep = 2 * math.pi * e.value / total;
      canvas.drawArc(
        rect,
        start,
        sweep,
        false,
        Paint()
          ..color = e.key.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 20,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) => true;
}

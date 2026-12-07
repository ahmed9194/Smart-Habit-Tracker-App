import 'package:flutter/material.dart';

enum HabitCategory {
  health('Health', Icons.favorite, Color(0xFFE5484D)),
  fitness('Fitness', Icons.fitness_center, Color(0xFFF76808)),
  study('Study', Icons.school, Color(0xFF3E63DD)),
  work('Work', Icons.work, Color(0xFF8E4EC6)),
  mind('Mind', Icons.self_improvement, Color(0xFF12A594)),
  other('Other', Icons.star, Color(0xFF978365));

  const HabitCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;

  static HabitCategory fromName(String? name) => HabitCategory.values
      .firstWhere((c) => c.name == name, orElse: () => HabitCategory.other);
}

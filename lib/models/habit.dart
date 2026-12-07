import 'habit_category.dart';

class Habit {
  const Habit({
    this.id,
    required this.name,
    this.description = '',
    this.category = HabitCategory.other,
    this.reminderMinutes,
    required this.createdAt,
  });

  /// Null until the habit is saved in the database.
  final int? id;
  final String name;
  final String description;
  final HabitCategory category;

  /// Reminder time as minutes after midnight, or null for no reminder.
  final int? reminderMinutes;
  final DateTime createdAt;

  Habit copyWith({
    int? id,
    String? name,
    String? description,
    HabitCategory? category,
    int? Function()? reminderMinutes,
  }) {
    return Habit(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      reminderMinutes:
          reminderMinutes != null ? reminderMinutes() : this.reminderMinutes,
      createdAt: createdAt,
    );
  }

  /// Converts the habit to a SQLite row.
  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'description': description,
        'category': category.name,
        'reminder_minutes': reminderMinutes,
        'created_at': createdAt.toIso8601String(),
      };

  /// Builds a habit from a SQLite row.
  factory Habit.fromMap(Map<String, Object?> map) => Habit(
        id: map['id'] as int?,
        name: map['name'] as String,
        description: map['description'] as String? ?? '',
        category: HabitCategory.fromName(map['category'] as String?),
        reminderMinutes: map['reminder_minutes'] as int?,
        createdAt: DateTime.parse(map['created_at'] as String),
      );
}

import '../models/habit.dart';

/// The storage operations the app needs. The UI never talks to SQL directly.
abstract class HabitRepository {
  Future<List<Habit>> getHabits();

  /// Saves a new habit and returns it with its database id.
  Future<Habit> insertHabit(Habit habit);

  Future<void> updateHabit(Habit habit);

  Future<void> deleteHabit(int id);

  /// habit id -> set of days (yyyy-MM-dd) on which it was done.
  Future<Map<int, Set<String>>> getCompletions();

  Future<void> setDone(int habitId, String day, bool done);
}

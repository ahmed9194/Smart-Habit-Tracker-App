import '../models/habit.dart';
import 'habit_repository.dart';

/// Keeps data in memory only. Used by the automated tests.
class MemoryHabitRepository implements HabitRepository {
  final List<Habit> _habits = [];
  final Map<int, Set<String>> _done = {};
  int _nextId = 1;

  @override
  Future<List<Habit>> getHabits() async => _habits.reversed.toList();

  @override
  Future<Habit> insertHabit(Habit habit) async {
    final saved = habit.copyWith(id: _nextId++);
    _habits.add(saved);
    return saved;
  }

  @override
  Future<void> updateHabit(Habit habit) async {
    final i = _habits.indexWhere((h) => h.id == habit.id);
    if (i != -1) _habits[i] = habit;
  }

  @override
  Future<void> deleteHabit(int id) async {
    _habits.removeWhere((h) => h.id == id);
    _done.remove(id);
  }

  @override
  Future<Map<int, Set<String>>> getCompletions() async =>
      {for (final e in _done.entries) e.key: {...e.value}};

  @override
  Future<void> setDone(int habitId, String day, bool done) async {
    final days = _done.putIfAbsent(habitId, () => <String>{});
    done ? days.add(day) : days.remove(day);
  }
}

import 'package:flutter/foundation.dart';

import '../data/habit_repository.dart';
import '../models/habit.dart';
import '../models/habit_category.dart';
import '../utils/date_utils.dart';

enum StatusFilter { all, done, pending }

class DayStat {
  const DayStat(this.day, this.done, this.total);

  final DateTime day;
  final int done;
  final int total;

  double get ratio => total == 0 ? 0 : done / total;
}

/// Holds the habits and all the logic about them (state management).
class HabitProvider extends ChangeNotifier {
  HabitProvider(this._repository, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final HabitRepository _repository;
  final DateTime Function() _clock;

  List<Habit> _habits = [];
  Map<int, Set<String>> _completions = {};
  bool loading = true;
  String? error;

  String _search = '';
  HabitCategory? _category;
  StatusFilter _status = StatusFilter.all;

  List<Habit> get habits => List.unmodifiable(_habits);
  DateTime get today => dateOnly(_clock());
  DateTime get now => _clock();
  String get search => _search;
  HabitCategory? get category => _category;
  StatusFilter get status => _status;

  Future<void> load() async {
    try {
      _habits = await _repository.getHabits();
      _completions = await _repository.getCompletions();
      error = null;
    } catch (e) {
      error = 'Could not open the database: $e';
    }
    loading = false;
    notifyListeners();
  }

  // ---- Add / edit / delete ----

  Future<void> add(Habit habit) async {
    final saved = await _repository.insertHabit(habit);
    _habits = [saved, ..._habits];
    notifyListeners();
  }

  Future<void> update(Habit habit) async {
    await _repository.updateHabit(habit);
    _habits = [for (final h in _habits) h.id == habit.id ? habit : h];
    notifyListeners();
  }

  Future<void> delete(int id) async {
    await _repository.deleteHabit(id);
    _habits = _habits.where((h) => h.id != id).toList();
    _completions.remove(id);
    notifyListeners();
  }

  // ---- Done / Not done ----

  bool isDone(int habitId, [DateTime? day]) =>
      _completions[habitId]?.contains(dateKey(day ?? today)) ?? false;

  Future<void> setDone(int habitId, bool done, [DateTime? day]) async {
    final key = dateKey(day ?? today);
    await _repository.setDone(habitId, key, done);
    final days = _completions.putIfAbsent(habitId, () => <String>{});
    done ? days.add(key) : days.remove(key);
    notifyListeners();
  }

  // ---- Search and filters ----

  void setSearch(String value) {
    _search = value;
    notifyListeners();
  }

  void setCategory(HabitCategory? value) {
    _category = value;
    notifyListeners();
  }

  void setStatus(StatusFilter value) {
    _status = value;
    notifyListeners();
  }

  List<Habit> get filteredHabits {
    final query = _search.trim().toLowerCase();
    return _habits.where((h) {
      if (query.isNotEmpty &&
          !h.name.toLowerCase().contains(query) &&
          !h.description.toLowerCase().contains(query)) {
        return false;
      }
      if (_category != null && h.category != _category) return false;
      return switch (_status) {
        StatusFilter.all => true,
        StatusFilter.done => isDone(h.id!),
        StatusFilter.pending => !isDone(h.id!),
      };
    }).toList();
  }

  // ---- Progress and statistics ----

  int get doneToday => _habits.where((h) => isDone(h.id!)).length;

  double get todayProgress =>
      _habits.isEmpty ? 0 : doneToday / _habits.length;

  /// A habit counts on a day if it existed then, or was marked done then.
  DayStat statFor(DateTime day) {
    final active = _habits.where(
        (h) => !dateOnly(h.createdAt).isAfter(day) || isDone(h.id!, day));
    return DayStat(
        day, active.where((h) => isDone(h.id!, day)).length, active.length);
  }

  /// The last 7 days, oldest first, ending today.
  List<DayStat> get weeklyStats =>
      [for (var i = 6; i >= 0; i--) statFor(addDays(today, -i))];

  double get weeklyRate {
    var done = 0, total = 0;
    for (final s in weeklyStats) {
      done += s.done;
      total += s.total;
    }
    return total == 0 ? 0 : done / total;
  }

  /// Consecutive days done. An unfinished today does not break the streak.
  int streak(int habitId) {
    var day = isDone(habitId) ? today : addDays(today, -1);
    var count = 0;
    while (isDone(habitId, day)) {
      count++;
      day = addDays(day, -1);
    }
    return count;
  }

  int get bestCurrentStreak => _habits.fold(
      0, (best, h) => streak(h.id!) > best ? streak(h.id!) : best);

  Map<HabitCategory, int> get categoryCounts {
    final counts = <HabitCategory, int>{};
    for (final h in _habits) {
      counts[h.category] = (counts[h.category] ?? 0) + 1;
    }
    return counts;
  }

  /// Habits whose reminder time has passed today and are still not done.
  List<Habit> get dueReminders {
    final minutes = now.hour * 60 + now.minute;
    return _habits
        .where((h) =>
            h.reminderMinutes != null &&
            h.reminderMinutes! <= minutes &&
            !isDone(h.id!))
        .toList()
      ..sort((a, b) => a.reminderMinutes!.compareTo(b.reminderMinutes!));
  }

  /// Redraws time-dependent parts (reminders, date change).
  void tick() => notifyListeners();
}

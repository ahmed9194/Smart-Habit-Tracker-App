import 'package:flutter_test/flutter_test.dart';
import 'package:smart_habit_tracker/data/memory_habit_repository.dart';
import 'package:smart_habit_tracker/models/habit.dart';
import 'package:smart_habit_tracker/models/habit_category.dart';
import 'package:smart_habit_tracker/models/quote.dart';
import 'package:smart_habit_tracker/providers/habit_provider.dart';
import 'package:smart_habit_tracker/utils/validators.dart';

void main() {
  final now = DateTime(2026, 12, 5, 21, 0);
  Habit habit(String name, {int? reminder}) => Habit(
        name: name,
        category: HabitCategory.study,
        reminderMinutes: reminder,
        createdAt: DateTime(2026, 12, 1),
      );

  Future<HabitProvider> provider() async {
    final p = HabitProvider(MemoryHabitRepository(), clock: () => now);
    await p.load();
    return p;
  }

  test('form validation', () {
    expect(validateHabitName(''), isNotNull);
    expect(validateHabitName('  ab '), isNotNull);
    expect(validateHabitName('Read'), isNull);
  });

  test('JSON is converted to a Quote model', () {
    final q = Quote.fromJson({'id': 7, 'quote': 'Keep going', 'author': 'A'});
    expect(q.text, 'Keep going');
    expect(q.id, 7);
    expect(() => Quote.fromJson({'id': 1}), throwsFormatException);
  });

  test('Habit survives a round trip through its database map', () {
    final h = habit('Read', reminder: 540).copyWith(id: 3);
    expect(Habit.fromMap(h.toMap()).toMap(), h.toMap());
  });

  test('add, edit and delete', () async {
    final p = await provider();
    await p.add(habit('Read'));
    await p.update(p.habits.first.copyWith(name: 'Read 10 pages'));
    expect(p.habits.single.name, 'Read 10 pages');
    await p.delete(p.habits.single.id!);
    expect(p.habits, isEmpty);
  });

  test('progress, streak, filters, weekly stats and reminders', () async {
    final p = await provider();
    await p.add(habit('Read', reminder: 9 * 60));
    await p.add(habit('Walk', reminder: 23 * 60));
    final read = p.habits.firstWhere((h) => h.name == 'Read').id!;

    expect(p.dueReminders.map((h) => h.name), ['Read']);
    await p.setDone(read, true, DateTime(2026, 12, 4));
    expect(p.streak(read), 1);
    await p.setDone(read, true);
    expect(p.streak(read), 2);
    expect(p.todayProgress, 0.5);
    expect(p.dueReminders, isEmpty);

    p.setStatus(StatusFilter.pending);
    expect(p.filteredHabits.single.name, 'Walk');
    p.setStatus(StatusFilter.all);
    p.setSearch('rea');
    expect(p.filteredHabits.single.name, 'Read');
    p.setCategory(HabitCategory.health);
    expect(p.filteredHabits, isEmpty);

    expect(p.weeklyStats.length, 7);
    // 2 completions out of 2 habits x 5 days since they were created.
    expect(p.weeklyRate, closeTo(0.2, 0.0001));
  });
}

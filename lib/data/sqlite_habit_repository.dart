import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/habit.dart';
import 'habit_repository.dart';

class SqliteHabitRepository implements HabitRepository {
  SqliteHabitRepository._(this._db);

  final Database _db;

  static Future<SqliteHabitRepository> open() async {
    final path = p.join(await getDatabasesPath(), 'habits.db');
    final db = await openDatabase(
      path,
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE habits(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            description TEXT NOT NULL DEFAULT '',
            category TEXT NOT NULL,
            reminder_minutes INTEGER,
            created_at TEXT NOT NULL
          )''');
        await db.execute('''
          CREATE TABLE completions(
            habit_id INTEGER NOT NULL,
            day TEXT NOT NULL,
            PRIMARY KEY (habit_id, day),
            FOREIGN KEY (habit_id) REFERENCES habits(id) ON DELETE CASCADE
          )''');
      },
    );
    return SqliteHabitRepository._(db);
  }

  @override
  Future<List<Habit>> getHabits() async {
    final rows = await _db.query('habits', orderBy: 'id DESC');
    return rows.map(Habit.fromMap).toList();
  }

  @override
  Future<Habit> insertHabit(Habit habit) async {
    final id = await _db.insert('habits', habit.toMap());
    return habit.copyWith(id: id);
  }

  @override
  Future<void> updateHabit(Habit habit) async {
    await _db.update('habits', habit.toMap(),
        where: 'id = ?', whereArgs: [habit.id]);
  }

  @override
  Future<void> deleteHabit(int id) async {
    // Completions are removed too, thanks to ON DELETE CASCADE.
    await _db.delete('habits', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<Map<int, Set<String>>> getCompletions() async {
    final result = <int, Set<String>>{};
    for (final row in await _db.query('completions')) {
      result
          .putIfAbsent(row['habit_id'] as int, () => <String>{})
          .add(row['day'] as String);
    }
    return result;
  }

  @override
  Future<void> setDone(int habitId, String day, bool done) async {
    if (done) {
      await _db.insert('completions', {'habit_id': habitId, 'day': day},
          conflictAlgorithm: ConflictAlgorithm.ignore);
    } else {
      await _db.delete('completions',
          where: 'habit_id = ? AND day = ?', whereArgs: [habitId, day]);
    }
  }
}

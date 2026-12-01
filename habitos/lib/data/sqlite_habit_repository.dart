import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../domain/habit.dart';
import '../domain/habit_repository.dart';
import 'mappers.dart';

class SqliteHabitRepository implements HabitRepository {
  SqliteHabitRepository._(this._db);
  final Database _db;

  static Future<SqliteHabitRepository> open() async {
    final db = await openDatabase(
      p.join(await getDatabasesPath(), 'habitos.db'),
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE habits(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL, emoji TEXT NOT NULL, color_index INTEGER NOT NULL,
            type TEXT NOT NULL, unit TEXT NOT NULL, goal REAL,
            goal_mode TEXT NOT NULL, goal_period TEXT NOT NULL,
            start_date INTEGER NOT NULL, timer_start INTEGER,
            sort_order INTEGER NOT NULL)''');
        await db.execute('''
          CREATE TABLE entries(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            habit_id INTEGER NOT NULL, at INTEGER NOT NULL,
            value REAL NOT NULL, note TEXT NOT NULL)''');
        await db.execute(
          'CREATE INDEX entries_habit_at ON entries(habit_id, at)',
        );
      },
    );
    return SqliteHabitRepository._(db);
  }

  @override
  Future<List<Habit>> habits() async =>
      (await _db.query('habits')).map(HabitMap.fromMap).toList();

  @override
  Future<List<Entry>> entries() async =>
      (await _db.query('entries')).map(EntryMap.fromMap).toList();

  @override
  Future<Habit> saveHabit(Habit habit) async {
    if (habit.id == null) {
      final id = await _db.insert('habits', habit.toMap()..remove('id'));
      return habit.copyWith(id: id);
    }
    await _db.update(
      'habits',
      habit.toMap(),
      where: 'id = ?',
      whereArgs: [habit.id],
    );
    return habit;
  }

  @override
  Future<void> deleteHabit(int id) => _db.transaction((txn) async {
    await txn.delete('entries', where: 'habit_id = ?', whereArgs: [id]);
    await txn.delete('habits', where: 'id = ?', whereArgs: [id]);
  });

  @override
  Future<Entry> saveEntry(Entry entry) async {
    if (entry.id == null) {
      final id = await _db.insert('entries', entry.toMap()..remove('id'));
      return entry.copyWith(id: id);
    }
    await _db.update(
      'entries',
      entry.toMap(),
      where: 'id = ?',
      whereArgs: [entry.id],
    );
    return entry;
  }

  @override
  Future<void> deleteEntry(int id) =>
      _db.delete('entries', where: 'id = ?', whereArgs: [id]);

  @override
  Future<void> replaceAll(List<Habit> habits, List<Entry> entries) =>
      _db.transaction((txn) async {
        await txn.delete('entries');
        await txn.delete('habits');
        final batch = txn.batch();
        for (final h in habits) {
          batch.insert('habits', h.toMap());
        }
        for (final e in entries) {
          batch.insert('entries', e.toMap());
        }
        await batch.commit(noResult: true);
      });
}

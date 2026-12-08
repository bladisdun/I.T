import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../domain/habit.dart';
import '../domain/habit_repository.dart';
import 'mappers.dart';

const _settingsTable =
    'CREATE TABLE settings(key TEXT PRIMARY KEY, value TEXT NOT NULL)';

class SqliteHabitRepository implements HabitRepository {
  SqliteHabitRepository._(this._db);
  final Database _db;

  /// [factory] y [path] existen para poder probar con una base de pruebas.
  static Future<SqliteHabitRepository> open({
    DatabaseFactory? factory,
    String? path,
  }) async {
    final f = factory ?? databaseFactory;
    final db = await f.openDatabase(
      path ?? p.join(await f.getDatabasesPath(), 'habitos.db'),
      options: OpenDatabaseOptions(
        version: 3,
        onUpgrade: (db, oldVersion, _) async {
          // v2: marca explícita de "no lo hice" en los registros.
          if (oldVersion < 2) {
            await db.execute(
              'ALTER TABLE entries ADD COLUMN missed INTEGER NOT NULL DEFAULT 0',
            );
          }
          // v3: recordatorio por hábito y tabla de ajustes.
          if (oldVersion < 3) {
            await db.execute('ALTER TABLE habits ADD COLUMN reminder INTEGER');
            await db.execute(_settingsTable);
          }
        },
        onCreate: (db, _) async {
          await db.execute('''
          CREATE TABLE habits(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL, emoji TEXT NOT NULL, color_index INTEGER NOT NULL,
            type TEXT NOT NULL, unit TEXT NOT NULL, goal REAL,
            goal_mode TEXT NOT NULL, goal_period TEXT NOT NULL,
            start_date INTEGER NOT NULL, timer_start INTEGER,
            sort_order INTEGER NOT NULL, reminder INTEGER)''');
          await db.execute('''
          CREATE TABLE entries(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            habit_id INTEGER NOT NULL, at INTEGER NOT NULL,
            value REAL NOT NULL, note TEXT NOT NULL,
            missed INTEGER NOT NULL DEFAULT 0)''');
          await db.execute(
            'CREATE INDEX entries_habit_at ON entries(habit_id, at)',
          );
          await db.execute(_settingsTable);
        },
      ),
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
  Future<Map<String, String>> settings() async => {
    for (final r in await _db.query('settings'))
      r['key'] as String: r['value'] as String,
  };

  @override
  Future<void> saveSetting(String key, String value) => _db.insert('settings', {
    'key': key,
    'value': value,
  }, conflictAlgorithm: ConflictAlgorithm.replace);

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

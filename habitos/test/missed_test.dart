import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:habitos/application/habit_controller.dart';
import 'package:habitos/data/backup_codec.dart';
import 'package:habitos/data/memory_habit_repository.dart';
import 'package:habitos/data/sqlite_habit_repository.dart';
import 'package:habitos/domain/habit.dart';
import 'package:habitos/domain/habit_log.dart';
import 'package:habitos/domain/measure_type.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

final today = DateTime(2026, 12, 10);
DateTime d(int day) => DateTime(2026, 12, day, 9);

Habit habit(MeasureType t, {double? goal, GoalMode mode = GoalMode.atLeast}) =>
    Habit(
      id: 1,
      name: 'x',
      type: t,
      goal: goal,
      goalMode: mode,
      startDate: DateTime(2026, 12, 1),
    );

Entry done(DateTime at) => Entry(habitId: 1, at: at, value: 1);
Entry miss(DateTime at) => Entry(habitId: 1, at: at, value: 0, missed: true);
HabitLog log(Habit h, List<Entry> es) => HabitLog(h, es, today: today);

void main() {
  group('dominio', () {
    test('un día marcado es "missed", distinto de "sin registro"', () {
      final l = log(habit(MeasureType.check), [miss(d(8))]);
      expect(l.resultOn(d(8)).status, DayStatus.missed);
      expect(l.resultOn(d(8)).done, isFalse);
      expect(l.resultOn(d(7)).status, DayStatus.empty);
      expect(l.missedCount, 1);
    });

    test('las marcas no cuentan como registros con valor', () {
      final l = log(habit(MeasureType.quantity), [miss(d(8)), done(d(9))]);
      expect(l.entries.length, 1);
      expect(l.summary().loggedDays, 1);
      expect(l.loggedOn(d(8)), isFalse);
    });

    test('marcar hoy como no hecho corta la racha de inmediato', () {
      final base = [done(d(7)), done(d(8)), done(d(9))];
      expect(log(habit(MeasureType.check), base).streaks().current, 3);
      expect(
        log(habit(MeasureType.check), [...base, miss(d(10))]).streaks().current,
        0,
      );
    });

    test('no se ofrece en "sin hacerlo" ni en límites de cantidad/tiempo', () {
      expect(log(habit(MeasureType.abstain), []).canMarkMissed, isFalse);
      expect(
        log(
          habit(MeasureType.duration, goal: 30, mode: GoalMode.atMost),
          [],
        ).canMarkMissed,
        isFalse,
      );
      expect(
        log(habit(MeasureType.duration, goal: 30), []).canMarkMissed,
        isTrue,
      );
      expect(log(habit(MeasureType.check), []).canMarkMissed, isTrue);
    });
  });

  group('controlador', () {
    final now = DateTime(2026, 12, 10, 15);
    late HabitController c;
    late Habit h;

    setUp(() async {
      c = HabitController(MemoryHabitRepository(), clock: () => now);
      await c.load();
      await c.saveHabit(
        Habit(
          name: 'Leer',
          type: MeasureType.check,
          startDate: DateTime(2026, 12, 1),
        ),
      );
      h = c.habits.single;
    });

    test(
      'el Sí/No cicla: pendiente → hecho → no lo hice → pendiente',
      () async {
        await c.cycleCheck(h, c.today);
        expect(c.logOf(h).loggedOn(c.today), isTrue);
        await c.cycleCheck(h, c.today);
        expect(c.logOf(h).missedOn(c.today), isTrue);
        expect(c.logOf(h).loggedOn(c.today), isFalse);
        await c.cycleCheck(h, c.today);
        expect(c.logOf(h).missedOn(c.today), isFalse);
        expect(c.logOf(h).loggedOn(c.today), isFalse);
      },
    );

    test('registrar un valor anula la marca de ese día', () async {
      await c.saveHabit(
        Habit(
          name: 'Agua',
          type: MeasureType.count,
          startDate: DateTime(2026, 12, 1),
        ),
      );
      final water = c.habits.last;
      await c.markMissed(water, c.today);
      expect(c.logOf(water).missedOn(c.today), isTrue);
      await c.add(water, c.today, 1);
      expect(c.logOf(water).missedOn(c.today), isFalse);
      expect(c.logOf(water).valueOn(c.today), 1);
    });

    test(
      'marcar "no lo hice" borra lo registrado ese día; deshacer lo quita',
      () async {
        await c.toggleCheck(h, c.today);
        await c.markMissed(h, c.today);
        expect(c.logOf(h).entries, isEmpty);
        await c.clearMissed(h, c.today);
        expect(c.logOf(h).missedOn(c.today), isFalse);
      },
    );

    test('no marca en hábitos que no lo admiten', () async {
      await c.saveHabit(
        Habit(
          name: 'Sin azúcar',
          type: MeasureType.abstain,
          startDate: DateTime(2026, 12, 1),
        ),
      );
      final a = c.habits.last;
      await c.markMissed(a, c.today);
      expect(c.logOf(a).missedOn(c.today), isFalse);
    });

    test('la copia de seguridad conserva las marcas', () async {
      await c.markMissed(h, c.today);
      final other = HabitController(MemoryHabitRepository(), clock: () => now);
      await other.load();
      await other.importBackup(c.exportBackup());
      expect(other.logOf(other.habits.single).missedOn(other.today), isTrue);
    });

    test('lee copias antiguas, sin el campo "missed"', () {
      const legacy =
          '{"app":"habitos","version":1,"habits":[{"id":1,"name":"A","emoji":"book-open",'
          '"color_index":0,"type":"check","unit":"","goal":null,"goal_mode":"atLeast",'
          '"goal_period":"day","start_date":1,"timer_start":null,"sort_order":0}],'
          '"entries":[{"id":1,"habit_id":1,"at":1000,"value":1.0,"note":""}]}';
      final data = BackupCodec.decode(legacy);
      expect(data.entries.single.missed, isFalse);
    });
  });

  group('SQLite', () {
    setUpAll(sqfliteFfiInit);

    test('migra una base v1 con datos a v2 sin perderlos', () async {
      final dir = Directory.systemTemp.createTempSync('habitos_db');
      final path = '${dir.path}/habitos.db';
      addTearDown(() => dir.deleteSync(recursive: true));

      // Base creada como la dejaba la versión 1 de la app.
      final old = await databaseFactoryFfi.openDatabase(
        path,
        options: OpenDatabaseOptions(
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
          },
        ),
      );
      await old.insert('habits', {
        'name': 'Leer',
        'emoji': 'book-open',
        'color_index': 0,
        'type': 'check',
        'unit': '',
        'goal_mode': 'atLeast',
        'goal_period': 'day',
        'start_date': 1000,
        'sort_order': 0,
      });
      await old.insert('entries', {
        'habit_id': 1,
        'at': 2000,
        'value': 1.0,
        'note': '',
      });
      await old.close();

      final repo = await SqliteHabitRepository.open(
        factory: databaseFactoryFfi,
        path: path,
      );
      final entries = await repo.entries();
      expect(entries.single.missed, isFalse);
      expect((await repo.habits()).single.name, 'Leer');

      // La columna nueva funciona y persiste.
      await repo.saveEntry(
        Entry(habitId: 1, at: DateTime(2026, 12, 3), value: 0, missed: true),
      );
      expect((await repo.entries()).where((e) => e.missed).length, 1);
    });

    test('una base nueva se crea ya en v2', () async {
      final repo = await SqliteHabitRepository.open(
        factory: databaseFactoryFfi,
        path: inMemoryDatabasePath,
      );
      final saved = await repo.saveEntry(
        Entry(habitId: 1, at: DateTime(2026, 12, 3), value: 0, missed: true),
      );
      expect(saved.missed, isTrue);
      expect((await repo.entries()).single.missed, isTrue);
    });
  });
}

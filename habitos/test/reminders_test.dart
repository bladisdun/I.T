import 'dart:io';

import 'package:material_ui/material_ui.dart'
    show Scrollable, Switch, TextField;
import 'package:flutter_test/flutter_test.dart';
import 'package:habitos/app.dart';
import 'package:habitos/application/habit_controller.dart';
import 'package:habitos/application/notification_service.dart';
import 'package:habitos/application/reminder_scheduler.dart';
import 'package:habitos/data/backup_codec.dart';
import 'package:habitos/data/memory_habit_repository.dart';
import 'package:habitos/data/sqlite_habit_repository.dart';
import 'package:habitos/domain/habit.dart';
import 'package:habitos/domain/habit_log.dart';
import 'package:habitos/domain/measure_type.dart';
import 'package:habitos/domain/reminder_planner.dart';
import 'package:habitos/domain/reminder_settings.dart';
import 'package:habitos/presentation/form/habit_form_screen.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Servicio de notificaciones falso: registra lo que se le pide.
class FakeNotifications implements NotificationService {
  FakeNotifications({
    this.granted = false,
    this.canSupport = true,
    this.grantOnRequest = false,
  });
  bool granted;

  /// Simula que el usuario acepta el diálogo del sistema.
  bool grantOnRequest;
  final bool canSupport;
  int permissionRequests = 0;
  int tests = 0;
  List<PlannedReminder> scheduled = const [];
  int replaceCalls = 0;

  @override
  bool get supported => canSupport;
  @override
  Future<void> init() async {}
  @override
  Future<bool> permissionGranted() async => granted;
  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    if (grantOnRequest) granted = true;
    return granted;
  }

  @override
  Future<void> replaceAll(List<PlannedReminder> reminders) async {
    replaceCalls++;
    scheduled = reminders;
  }

  @override
  Future<void> showTest() async => tests++;
  @override
  Future<void> openSystemSettings() async {}
}

final now = DateTime(2026, 12, 10, 10); // jueves 10:00

Habit habit(int id, {int? reminder, MeasureType type = MeasureType.check}) =>
    Habit(
      id: id,
      name: 'H$id',
      type: type,
      startDate: DateTime(2026, 12, 1),
      reminderMinutes: reminder,
    );

Entry done(int habitId, [DateTime? at]) =>
    Entry(habitId: habitId, at: at ?? DateTime(2026, 12, 10, 9), value: 1);
Entry miss(int habitId) => Entry(
  habitId: habitId,
  at: DateTime(2026, 12, 10, 9),
  value: 0,
  missed: true,
);

List<PlannedReminder> plan(
  List<Habit> habits, {
  List<Entry> entries = const [],
  ReminderSettings settings = const ReminderSettings(),
  DateTime? at,
}) => ReminderPlanner.plan(
  habits: habits,
  logOf: (h) =>
      HabitLog(h, entries.where((e) => e.habitId == h.id), today: at ?? now),
  settings: settings,
  now: at ?? now,
);

void main() {
  group('planificador', () {
    test('hábito pendiente: aviso de hoy y diario desde mañana', () {
      final p = plan([habit(1, reminder: 20 * 60)]);
      expect(p, hasLength(2));
      final today = p.firstWhere((r) => !r.repeatsDaily);
      final daily = p.firstWhere((r) => r.repeatsDaily);
      expect(today.at, DateTime(2026, 12, 10, 20));
      expect(daily.at, DateTime(2026, 12, 11, 20));
      expect(today.title, 'H1');
      expect(today.id, isNot(daily.id));
    });

    test('si ya lo cumpliste, no hay aviso de hoy pero sí el diario', () {
      final p = plan([habit(1, reminder: 20 * 60)], entries: [done(1)]);
      expect(p.where((r) => !r.repeatsDaily), isEmpty);
      expect(p.where((r) => r.repeatsDaily), hasLength(1));
    });

    test('si marcaste "no lo hice", tampoco avisa hoy', () {
      final p = plan([habit(1, reminder: 20 * 60)], entries: [miss(1)]);
      expect(p.where((r) => !r.repeatsDaily), isEmpty);
    });

    test('si la hora de hoy ya pasó, solo queda el diario', () {
      final p = plan([habit(1, reminder: 8 * 60)]);
      expect(p, hasLength(1));
      expect(p.single.repeatsDaily, isTrue);
      expect(p.single.at, DateTime(2026, 12, 11, 8));
    });

    test('sin recordatorio no se programa nada', () {
      expect(plan([habit(1), habit(2)]), isEmpty);
    });

    test(
      'repaso del día: cuenta los pendientes y concuerda singular/plural',
      () {
        const s = ReminderSettings(reviewEnabled: true);
        final habits = [habit(1), habit(2), habit(3)];
        var p = plan(habits, settings: s);
        expect(
          p.firstWhere((r) => r.id == ReminderPlanner.reviewTodayId).body,
          'Te faltan 3 hábitos por registrar hoy.',
        );
        p = plan(habits, settings: s, entries: [done(1), done(2)]);
        expect(
          p.firstWhere((r) => r.id == ReminderPlanner.reviewTodayId).body,
          'Te falta 1 hábito por registrar hoy.',
        );
      },
    );

    test('repaso: si todo está hecho no avisa hoy; el diario sigue', () {
      const s = ReminderSettings(reviewEnabled: true);
      final p = plan(
        [habit(1), habit(2)],
        settings: s,
        entries: [done(1), done(2)],
      );
      expect(p.where((r) => r.id == ReminderPlanner.reviewTodayId), isEmpty);
      final daily = p.singleWhere((r) => r.id == ReminderPlanner.reviewDailyId);
      expect(daily.repeatsDaily, isTrue);
      expect(daily.at, DateTime(2026, 12, 11, 21));
    });

    test('repaso desactivado no programa nada', () {
      expect(plan([habit(1)]), isEmpty);
    });

    test('los identificadores no chocan entre hábitos ni con el repaso', () {
      final habits = [for (var i = 1; i <= 50; i++) habit(i, reminder: 600)];
      final ids = [
        for (final h in habits) ...[
          ReminderPlanner.todayIdFor(h),
          ReminderPlanner.dailyIdFor(h),
        ],
        ReminderPlanner.reviewTodayId,
        ReminderPlanner.reviewDailyId,
        ReminderPlanner.testId,
      ];
      expect(ids.toSet().length, ids.length);
    });
  });

  group('programador', () {
    late HabitController c;
    late FakeNotifications fake;
    late ReminderScheduler scheduler;

    setUp(() async {
      c = HabitController(MemoryHabitRepository(), clock: () => now);
      await c.load();
      fake = FakeNotifications();
      scheduler = ReminderScheduler(
        c,
        fake,
        clock: () => now,
        observeLifecycle: false,
      );
    });

    test('envía la agenda al servicio', () async {
      await c.saveHabit(
        Habit(
          name: 'Leer',
          startDate: DateTime(2026, 12, 1),
          reminderMinutes: 20 * 60,
        ),
      );
      await scheduler.sync();
      expect(fake.scheduled, hasLength(2));
    });

    test('registrar el hábito quita el aviso de hoy', () async {
      await c.saveHabit(
        Habit(
          name: 'Leer',
          startDate: DateTime(2026, 12, 1),
          reminderMinutes: 20 * 60,
        ),
      );
      await scheduler.sync();
      expect(fake.scheduled.where((r) => !r.repeatsDaily), hasLength(1));

      await c.toggleCheck(c.habits.single, c.today);
      await scheduler.sync();
      expect(fake.scheduled.where((r) => !r.repeatsDaily), isEmpty);
      expect(fake.scheduled.where((r) => r.repeatsDaily), hasLength(1));
    });

    test('activar el repaso lo agrega a la agenda', () async {
      await c.saveHabit(Habit(name: 'Leer', startDate: DateTime(2026, 12, 1)));
      await scheduler.sync();
      expect(fake.scheduled, isEmpty);
      await c.saveReminders(const ReminderSettings(reviewEnabled: true));
      await scheduler.sync();
      expect(
        fake.scheduled.map((r) => r.id),
        contains(ReminderPlanner.reviewDailyId),
      );
    });

    test(
      'un cambio programa solo tras una breve espera (no una vez por toque)',
      () async {
        final s = ReminderScheduler(
          c,
          fake,
          clock: () => now,
          debounce: const Duration(milliseconds: 50),
          observeLifecycle: false,
        )..start();
        addTearDown(s.dispose);
        await c.saveHabit(Habit(name: 'A', startDate: DateTime(2026, 12, 1)));
        await c.saveHabit(Habit(name: 'B', startDate: DateTime(2026, 12, 1)));
        await c.saveHabit(Habit(name: 'C', startDate: DateTime(2026, 12, 1)));
        await Future<void>.delayed(const Duration(milliseconds: 200));
        expect(fake.replaceCalls, 1);
      },
    );

    test('sin soporte (web) no hace nada', () async {
      final noSupport = FakeNotifications(canSupport: false);
      final s = ReminderScheduler(
        c,
        noSupport,
        clock: () => now,
        observeLifecycle: false,
      );
      await s.sync();
      expect(noSupport.replaceCalls, 0);
    });
  });

  group('datos', () {
    test('los ajustes se guardan y se recuperan', () async {
      final repo = MemoryHabitRepository();
      final a = HabitController(repo, clock: () => now);
      await a.load();
      await a.saveReminders(
        const ReminderSettings(
          reviewEnabled: true,
          reviewMinutes: 22 * 60 + 30,
        ),
      );
      final b = HabitController(repo, clock: () => now);
      await b.load();
      expect(b.reminders.reviewEnabled, isTrue);
      expect(b.reminders.reviewMinutes, 22 * 60 + 30);
    });

    test('el recordatorio del hábito viaja en la copia de seguridad', () async {
      final c = HabitController(MemoryHabitRepository(), clock: () => now);
      await c.load();
      await c.saveHabit(
        Habit(
          name: 'Leer',
          startDate: DateTime(2026, 12, 1),
          reminderMinutes: 450,
        ),
      );
      final other = HabitController(MemoryHabitRepository(), clock: () => now);
      await other.load();
      await other.importBackup(c.exportBackup());
      expect(other.habits.single.reminderMinutes, 450);
    });

    test('una copia antigua (sin recordatorio) se lee como "sin aviso"', () {
      const legacy =
          '{"app":"habitos","version":1,"habits":[{"id":1,"name":"A","emoji":"book-open",'
          '"color_index":0,"type":"check","unit":"","goal":null,"goal_mode":"atLeast",'
          '"goal_period":"day","start_date":1,"timer_start":null,"sort_order":0}],'
          '"entries":[]}';
      expect(BackupCodec.decode(legacy).habits.single.reminderMinutes, isNull);
    });
  });

  group('SQLite v3', () {
    setUpAll(sqfliteFfiInit);

    test('migra una base v2 con datos y conserva todo', () async {
      final dir = Directory.systemTemp.createTempSync('habitos_db3');
      final path = '${dir.path}/habitos.db';
      addTearDown(() => dir.deleteSync(recursive: true));

      // Base tal como la dejaba la versión 2 de la app.
      final old = await databaseFactoryFfi.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: 2,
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
                value REAL NOT NULL, note TEXT NOT NULL,
                missed INTEGER NOT NULL DEFAULT 0)''');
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
        'missed': 1,
      });
      await old.close();

      final repo = await SqliteHabitRepository.open(
        factory: databaseFactoryFfi,
        path: path,
      );
      final habits = await repo.habits();
      expect(habits.single.name, 'Leer');
      expect(habits.single.reminderMinutes, isNull);
      expect((await repo.entries()).single.missed, isTrue);
      expect(await repo.settings(), isEmpty);

      // Lo nuevo funciona y persiste.
      await repo.saveHabit(habits.single.copyWith(reminderMinutes: 480));
      await repo.saveSetting('review_enabled', '1');
      await repo.saveSetting('review_enabled', '0'); // sustituye, no duplica
      expect((await repo.habits()).single.reminderMinutes, 480);
      expect(await repo.settings(), {'review_enabled': '0'});
    });
  });

  group('pantalla', () {
    late HabitController c;

    Future<FakeNotifications> open(
      WidgetTester tester, {
      bool granted = false,
    }) async {
      c = HabitController(MemoryHabitRepository());
      await c.load();
      await c.saveHabit(
        Habit(name: 'Leer', startDate: c.today, reminderMinutes: 20 * 60),
      );
      final fake = FakeNotifications(granted: granted);
      await tester.pumpWidget(
        HabitosApp(
          controller: c,
          scheduler: ReminderScheduler(c, fake, observeLifecycle: false),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Más opciones'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Recordatorios'));
      await tester.pumpAndSettle();
      return fake;
    }

    testWidgets('sin permiso: lo explica y permite pedirlo', (tester) async {
      final fake = await open(tester);
      expect(find.textContaining('Desactivadas'), findsOneWidget);
      fake.grantOnRequest = true;
      await tester.tap(find.text('Permitir'));
      await tester.pumpAndSettle();
      expect(fake.permissionRequests, 1);
      expect(find.textContaining('Activadas'), findsOneWidget);
    });

    testWidgets('con permiso: envía una notificación de prueba', (
      tester,
    ) async {
      final fake = await open(tester, granted: true);
      await tester.tap(find.text('Enviar una de prueba'));
      await tester.pumpAndSettle();
      expect(fake.tests, 1);
    });

    testWidgets('activar el repaso lo guarda y pide permiso', (tester) async {
      final fake = await open(tester);
      expect(c.reminders.reviewEnabled, isFalse);
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(c.reminders.reviewEnabled, isTrue);
      expect(fake.permissionRequests, 1);
    });

    testWidgets('lista los hábitos con aviso y su hora', (tester) async {
      await open(tester);
      expect(find.text('Leer'), findsOneWidget);
      expect(find.text('20:00'), findsOneWidget);
    });

    testWidgets('formulario: activar el aviso pide permiso y guarda la hora', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      c = HabitController(MemoryHabitRepository());
      await c.load();
      final fake = FakeNotifications();
      await tester.pumpWidget(
        HabitosApp(
          controller: c,
          scheduler: ReminderScheduler(c, fake, observeLifecycle: false),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('Nuevo hábito').first);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Meditar');
      await tester.scrollUntilVisible(
        find.text('Avisarme cada día'),
        300,
        scrollable: find
            .descendant(
              of: find.byType(HabitFormScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.tap(find.byType(Switch).last);
      await tester.pumpAndSettle();
      expect(fake.permissionRequests, 1);
      expect(find.text('20:00'), findsOneWidget); // hora por defecto

      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();
      expect(c.habits.single.name, 'Meditar');
      expect(c.habits.single.reminderMinutes, 20 * 60);
      semantics.dispose();
    });

    testWidgets('accesibilidad: zonas táctiles y controles con nombre', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await open(tester, granted: true);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });
  });
}

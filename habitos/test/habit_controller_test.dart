import 'package:flutter_test/flutter_test.dart';
import 'package:habitos/application/habit_controller.dart';
import 'package:habitos/data/backup_codec.dart';
import 'package:habitos/data/memory_habit_repository.dart';
import 'package:habitos/domain/habit.dart';
import 'package:habitos/domain/measure_type.dart';

void main() {
  final now = DateTime(2026, 12, 10, 15);
  late HabitController c;

  setUp(() async {
    c = HabitController(MemoryHabitRepository(), clock: () => now);
    await c.load();
  });

  Future<Habit> create(MeasureType t) async {
    await c.saveHabit(
      Habit(name: 'h', type: t, startDate: DateTime(2026, 12, 1)),
    );
    return c.habits.last;
  }

  test('sí/no: marcar y desmarcar un día', () async {
    final h = await create(MeasureType.check);
    await c.toggleCheck(h, c.today);
    expect(c.logOf(h).loggedOn(c.today), isTrue);
    await c.toggleCheck(h, c.today);
    expect(c.logOf(h).loggedOn(c.today), isFalse);
  });

  test('un registro de otro día no cae en el día equivocado', () async {
    final h = await create(MeasureType.count);
    final past = DateTime(2026, 12, 5);
    await c.add(h, past, 2);
    expect(c.logOf(h).valueOn(past), 2);
    expect(c.logOf(h).valueOn(DateTime(2026, 12, 4)), 0);
  });

  test('valoración reemplaza el valor del día', () async {
    final h = await create(MeasureType.rating);
    await c.setSingle(h, c.today, 2);
    await c.setSingle(h, c.today, 5);
    expect(c.logOf(h).valueOn(c.today), 5);
    expect(c.logOf(h).entries.length, 1);
  });

  test('cronómetro: guarda los minutos transcurridos', () async {
    var t = now;
    final c2 = HabitController(MemoryHabitRepository(), clock: () => t);
    await c2.load();
    await c2.saveHabit(
      Habit(
        name: 'Leer',
        type: MeasureType.duration,
        startDate: DateTime(2026, 12, 1),
      ),
    );
    var h = c2.habits.single;
    await c2.startTimer(h);
    h = c2.habits.single;
    expect(h.timerStart, isNotNull);
    t = now.add(const Duration(minutes: 25));
    await c2.stopTimer(h);
    expect(c2.habits.single.timerStart, isNull);
    expect(c2.logOf(c2.habits.single).valueOn(c2.today), closeTo(25, .1));
  });

  test('recaída reinicia el contador', () async {
    final h = await create(MeasureType.abstain);
    await c.relapse(h);
    expect(c.logOf(h).abstainedFor(now), Duration.zero);
  });

  test('copia de seguridad: exportar e importar conserva todo', () async {
    final h = await create(MeasureType.quantity);
    await c.add(h, c.today, 7.5, note: 'x');
    final json = c.exportBackup();

    final other = HabitController(MemoryHabitRepository(), clock: () => now);
    await other.load();
    await other.importBackup(json);
    expect(other.habits.single.name, 'h');
    expect(other.logOf(other.habits.single).valueOn(other.today), 7.5);
  });

  test(
    'importar texto inválido lanza FormatException y no borra nada',
    () async {
      await create(MeasureType.check);
      expect(() => c.importBackup('hola'), throwsFormatException);
      expect(() => BackupCodec.decode('{"app":"otra"}'), throwsFormatException);
      expect(c.habits, hasLength(1));
    },
  );

  test('eliminar un hábito borra sus registros', () async {
    final h = await create(MeasureType.count);
    await c.add(h, c.today, 1);
    await c.deleteHabit(h);
    expect(c.habits, isEmpty);
    expect(c.exportBackup(), contains('"entries": []'));
  });
}

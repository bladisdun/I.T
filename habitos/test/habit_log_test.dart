import 'package:flutter_test/flutter_test.dart';
import 'package:habitos/domain/habit.dart';
import 'package:habitos/domain/habit_log.dart';
import 'package:habitos/domain/measure_type.dart';

final today = DateTime(2026, 12, 10);
DateTime d(int day) => DateTime(2026, 12, day, 9);

Entry e(DateTime at, [double v = 1]) => Entry(habitId: 1, at: at, value: v);

Habit habit(
  MeasureType t, {
  double? goal,
  GoalMode m = GoalMode.atLeast,
  GoalPeriod p = GoalPeriod.day,
  int start = 1,
}) => Habit(
  id: 1,
  name: 'x',
  type: t,
  goal: goal,
  goalMode: m,
  goalPeriod: p,
  startDate: DateTime(2026, 12, start),
);

HabitLog log(Habit h, List<Entry> es) => HabitLog(h, es, today: today);

void main() {
  group('sí/no', () {
    test('racha actual no se rompe si hoy aún no está hecho', () {
      final l = log(habit(MeasureType.check), [e(d(7)), e(d(8)), e(d(9))]);
      expect(l.streaks().current, 3);
    });
    test('racha se rompe con un día vacío y guarda la mejor', () {
      final l = log(habit(MeasureType.check), [
        e(d(1)),
        e(d(2)),
        e(d(3)),
        e(d(4)),
        e(d(8)),
        e(d(9)),
        e(d(10)),
      ]);
      expect(l.streaks().current, 3);
      expect(l.streaks().best, 4);
    });
    test('tasa de cumplimiento sobre días con seguimiento', () {
      final l = log(habit(MeasureType.check, start: 9), [e(d(9))]);
      expect(l.completionRate(), .5); // 9 y 10; solo el 9 cumplido
    });
  });

  group('metas diarias', () {
    test('al menos: parcial y cumplido', () {
      final h = habit(MeasureType.quantity, goal: 10);
      final l = log(h, [e(d(9), 4), e(d(10), 10)]);
      expect(l.resultOn(d(9)).status, DayStatus.partial);
      expect(l.resultOn(d(9)).progress, closeTo(.4, 1e-9));
      expect(l.resultOn(d(10)).done, isTrue);
    });
    test('suma varios registros del mismo día', () {
      final l = log(habit(MeasureType.duration, goal: 30), [
        e(d(10), 20),
        e(d(10), 15),
      ]);
      expect(l.valueOn(d(10)), 35);
      expect(l.resultOn(d(10)).done, isTrue);
    });
    test('como máximo: sin registro cumple, pasarse es "over"', () {
      final h = habit(MeasureType.duration, goal: 30, m: GoalMode.atMost);
      final l = log(h, [e(d(9), 45)]);
      expect(l.resultOn(d(8)).done, isTrue);
      expect(l.resultOn(d(9)).status, DayStatus.over);
    });
    test('hora: despertar antes de las 6:30', () {
      final h = habit(MeasureType.timeOfDay, goal: 390, m: GoalMode.atMost);
      final l = log(h, [e(d(9), 380), e(d(10), 420)]);
      expect(l.resultOn(d(9)).done, isTrue);
      expect(l.resultOn(d(10)).status, DayStatus.over);
      expect(l.resultOn(d(8)).status, DayStatus.empty);
    });
    test('días futuros o anteriores al inicio no cuentan', () {
      final l = log(habit(MeasureType.check, start: 5), []);
      expect(l.resultOn(d(4)).status, DayStatus.none);
      expect(l.resultOn(d(11)).status, DayStatus.none);
    });
  });

  group('metas semanales', () {
    test('3 veces por semana: la racha cuenta semanas', () {
      final h = habit(MeasureType.check, goal: 3, p: GoalPeriod.week, start: 1);
      // 1 dic 2026 es martes. Semana 30 nov–6 dic: 3 días. Semana 7–13: en curso con 1.
      final l = log(h, [e(d(1)), e(d(3)), e(d(5)), e(d(8))]);
      expect(l.streaks().current, 1);
      expect(l.currentPeriodValue, 1);
    });
  });

  group('tiempo sin hacerlo', () {
    test('cuenta desde la última recaída', () {
      final h = habit(MeasureType.abstain);
      final l = log(h, [e(DateTime(2026, 12, 5, 8))]);
      final now = DateTime(2026, 12, 10, 12);
      expect(l.abstainedFor(now), const Duration(days: 5, hours: 4));
    });
    test('mejor racha considera todos los tramos', () {
      final h = habit(MeasureType.abstain);
      final l = log(h, [e(DateTime(2026, 12, 4)), e(DateTime(2026, 12, 6))]);
      final now = DateTime(2026, 12, 10);
      expect(l.bestAbstained(now), const Duration(days: 4)); // tramo 6→10
      expect(l.resultOn(DateTime(2026, 12, 4)).status, DayStatus.over);
      expect(l.resultOn(DateTime(2026, 12, 5)).done, isTrue);
    });
  });

  test('resumen', () {
    final l = log(habit(MeasureType.quantity), [
      e(d(9), 4),
      e(d(10), 6),
      e(d(10), 2),
    ]);
    final s = l.summary();
    expect(s.total, 12);
    expect(s.loggedDays, 2);
    expect(s.best, 8);
    expect(s.average, 6);
  });
}

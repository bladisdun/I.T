import '../core/dates.dart';
import 'habit.dart';
import 'measure_type.dart';

enum DayStatus { none, empty, missed, partial, done, over }

/// Resultado de un día. [progress] va de 0 a 1 y se usa para la intensidad
/// del color; [status] dice si cumplió la meta.
class DayResult {
  const DayResult(this.status, [this.progress = 0]);
  final DayStatus status;
  final double progress;
  bool get done => status == DayStatus.done;
}

class Streaks {
  const Streaks(this.current, this.best, this.unit);
  final int current;
  final int best;

  /// "días", "semanas" o "meses".
  final String unit;
}

class Summary {
  const Summary({
    required this.total,
    required this.loggedDays,
    required this.average,
    required this.best,
  });
  final double total;
  final int loggedDays;

  /// Promedio por día con registro (para valoración y hora, el promedio del valor).
  final double average;
  final double best;
}

/// Todos los cálculos de un hábito a partir de sus registros.
/// Es una clase pura (sin Flutter ni base de datos) para poder probarla.
class HabitLog {
  HabitLog(this.habit, Iterable<Entry> all, {required DateTime today})
    : today = dateOnly(today),
      entries = (all.where((e) => !e.missed).toList()
        ..sort((a, b) => b.at.compareTo(a.at))) {
    for (final e in entries) {
      _byDay.putIfAbsent(dateOnly(e.at), () => []).add(e);
    }
    for (final e in all) {
      if (e.missed) _missedDays.add(dateOnly(e.at));
    }
  }

  final Habit habit;
  final DateTime today;

  /// Registros con valor, del más reciente al más antiguo (sin marcas de "no lo hice").
  final List<Entry> entries;
  final Set<DateTime> _missedDays = {};
  final Map<DateTime, List<Entry>> _byDay = {};

  List<Entry> entriesOn(DateTime day) => _byDay[dateOnly(day)] ?? const [];
  bool loggedOn(DateTime day) => entriesOn(day).isNotEmpty;

  /// ¿Marcó ese día como "no lo hice"?
  bool missedOn(DateTime day) => _missedDays.contains(dateOnly(day));

  /// Días marcados como "no lo hice" desde que empezó el hábito.
  int get missedCount => _missedDays.where(isTracked).length;

  /// Los hábitos de tiempo sin hacerlo ya tienen "recaída", y un límite
  /// ("como máximo") no se puede "no hacer": ahí no se ofrece la marca.
  bool get canMarkMissed {
    if (habit.type == MeasureType.abstain) return false;
    final limit = habit.goal != null && habit.goalMode == GoalMode.atMost;
    return !(limit && habit.type.accumulates);
  }

  DateTime get _start => dateOnly(habit.startDate);

  bool isTracked(DateTime day) {
    final d = dateOnly(day);
    return !d.isBefore(_start) && !d.isAfter(today);
  }

  double valueOn(DateTime day) {
    final es = entriesOn(day);
    if (es.isEmpty) return 0;
    return switch (habit.type) {
      MeasureType.check => 1,
      MeasureType.rating || MeasureType.timeOfDay => es.first.value,
      _ => es.fold(0.0, (s, e) => s + e.value),
    };
  }

  /// ¿La meta se evalúa cada día?
  bool get _dailyGoal =>
      habit.goal != null &&
      habit.goalPeriod == GoalPeriod.day &&
      habit.type != MeasureType.check &&
      habit.type != MeasureType.abstain;

  DayResult resultOn(DateTime day) {
    final d = dateOnly(day);
    if (!isTracked(d)) return const DayResult(DayStatus.none);
    if (missedOn(d) && canMarkMissed) return const DayResult(DayStatus.missed);
    final v = valueOn(d);
    final logged = loggedOn(d);
    final t = habit.type;

    if (t == MeasureType.abstain) {
      return v == 0
          ? const DayResult(DayStatus.done, 1)
          : const DayResult(DayStatus.over, 1);
    }
    if (!_dailyGoal) {
      return logged
          ? const DayResult(DayStatus.done, 1)
          : const DayResult(DayStatus.empty);
    }
    final g = habit.goal!;
    if (habit.goalMode == GoalMode.atMost) {
      if (t == MeasureType.timeOfDay) {
        if (!logged) return const DayResult(DayStatus.empty);
        return v <= g
            ? const DayResult(DayStatus.done, 1)
            : const DayResult(DayStatus.over, 1);
      }
      if (v > g) return const DayResult(DayStatus.over, 1);
      // Un límite sin superar cuenta como cumplido aunque no haya registro.
      return DayResult(DayStatus.done, logged ? 1 : 0);
    }
    if (!logged) return const DayResult(DayStatus.empty);
    if (t == MeasureType.timeOfDay) {
      return v >= g
          ? const DayResult(DayStatus.done, 1)
          : const DayResult(DayStatus.partial, .4);
    }
    final p = g <= 0 ? 1.0 : (v / g).clamp(0.0, 1.0);
    return p >= 1
        ? const DayResult(DayStatus.done, 1)
        : DayResult(DayStatus.partial, p < .25 ? .25 : p);
  }

  /// Para tasas y rachas diarias: ¿cuenta el día como cumplido?
  bool dayDone(DateTime day) {
    if (_dailyGoal || habit.type == MeasureType.abstain) {
      return resultOn(day).done;
    }
    return loggedOn(day);
  }

  // ---- Metas por semana o por mes -------------------------------------

  GoalPeriod get _period =>
      (habit.goal != null && habit.type != MeasureType.abstain)
      ? habit.goalPeriod
      : GoalPeriod.day;

  DateTime _periodStart(DateTime d, GoalPeriod p) => switch (p) {
    GoalPeriod.day => dateOnly(d),
    GoalPeriod.week => startOfWeek(d),
    GoalPeriod.month => startOfMonth(d),
  };

  DateTime _nextPeriod(DateTime s, GoalPeriod p) => switch (p) {
    GoalPeriod.day => addDays(s, 1),
    GoalPeriod.week => addDays(s, 7),
    GoalPeriod.month => addMonths(s, 1),
  };

  /// Suma de los días del periodo que empieza en [start] (hasta hoy).
  double periodValue(DateTime start, GoalPeriod p) {
    var total = 0.0;
    final end = _nextPeriod(start, p);
    for (
      var d = start;
      d.isBefore(end) && !d.isAfter(today);
      d = addDays(d, 1)
    ) {
      total += valueOn(d);
    }
    return total;
  }

  /// Valor acumulado del periodo actual (para mostrar "3 / 5 esta semana").
  double get currentPeriodValue =>
      periodValue(_periodStart(today, habit.goalPeriod), habit.goalPeriod);

  bool _periodSuccess(DateTime start, GoalPeriod p) {
    if (p == GoalPeriod.day) return dayDone(start);
    final g = habit.goal!;
    final v = periodValue(start, p);
    return habit.goalMode == GoalMode.atMost ? v <= g : v >= g;
  }

  // ---- Rachas ----------------------------------------------------------

  Streaks streaks() {
    final unit = switch (_period) {
      GoalPeriod.day => 'días',
      GoalPeriod.week => 'semanas',
      GoalPeriod.month => 'meses',
    };
    if (habit.type == MeasureType.abstain) {
      return Streaks(
        abstainedFor(DateTime.now()).inDays,
        bestAbstained(DateTime.now()).inDays,
        unit,
      );
    }
    final results = <bool>[];
    final last = _periodStart(today, _period);
    for (
      var c = _periodStart(_start, _period);
      !c.isAfter(last);
      c = _nextPeriod(c, _period)
    ) {
      results.add(_periodSuccess(c, _period));
    }
    var best = 0, run = 0;
    for (final ok in results) {
      run = ok ? run + 1 : 0;
      if (run > best) best = run;
    }
    // El periodo en curso no rompe la racha mientras siga abierto.
    var i = results.length - 1;
    final brokenToday = _period == GoalPeriod.day && missedOn(today);
    if (i >= 0 && !results[i] && !brokenToday) i--;
    var current = 0;
    for (; i >= 0 && results[i]; i--) {
      current++;
    }
    return Streaks(current, best, unit);
  }

  // ---- Tiempo sin hacerlo ---------------------------------------------

  DateTime get lastRelapse =>
      entries.isEmpty ? habit.startDate : entries.first.at;

  Duration abstainedFor(DateTime now) {
    final d = now.difference(lastRelapse);
    return d.isNegative ? Duration.zero : d;
  }

  Duration bestAbstained(DateTime now) {
    final points = [habit.startDate, ...entries.reversed.map((e) => e.at), now];
    var best = Duration.zero;
    for (var i = 1; i < points.length; i++) {
      final gap = points[i].difference(points[i - 1]);
      if (gap > best) best = gap;
    }
    return best;
  }

  // ---- Estadísticas ----------------------------------------------------

  /// Porcentaje (0–1) de días cumplidos en los últimos [days] días.
  double completionRate({int days = 30}) {
    var tracked = 0, done = 0;
    for (var i = 0; i < days; i++) {
      final d = addDays(today, -i);
      if (!isTracked(d)) continue;
      tracked++;
      if (dayDone(d)) done++;
    }
    return tracked == 0 ? 0 : done / tracked;
  }

  /// Días cumplidos y días con seguimiento en los últimos [days] días (hoy incluido).
  ({int done, int tracked}) windowStats(int days) {
    var tracked = 0, done = 0;
    for (var i = 0; i < days; i++) {
      final d = addDays(today, -i);
      if (!isTracked(d)) continue;
      tracked++;
      if (dayDone(d)) done++;
    }
    return (done: done, tracked: tracked);
  }

  Summary summary() {
    final byDay = {for (final e in _byDay.keys) e: valueOn(e)};
    final values = byDay.values.toList();
    final total = values.fold(0.0, (s, v) => s + v);
    final n = values.length;
    return Summary(
      total: total,
      loggedDays: n,
      average: n == 0 ? 0 : total / n,
      best: values.isEmpty ? 0 : values.reduce((a, b) => a > b ? a : b),
    );
  }
}

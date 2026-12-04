import 'package:material_ui/material_ui.dart';

import '../../application/habit_scope.dart';
import '../../core/dates.dart';
import '../../core/theme.dart';
import '../../domain/habit.dart';
import '../../domain/habit_log.dart';
import '../../domain/measure_type.dart';
import '../../domain/value_format.dart';
import 'common.dart';
import 'habit_dots.dart';
import 'log_control.dart';

/// Fila de un hábito para un día: icono, nombre, avance y control de registro.
/// Sin tarjetas: las filas se separan con una línea fina.
class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.day,
    this.onTap,
  });
  final Habit habit;
  final DateTime day;
  final VoidCallback? onTap;

  static const _iconSize = 40.0;

  @override
  Widget build(BuildContext context) {
    final c = HabitScope.of(context);
    final t = context.tokens;
    final log = c.logOf(habit);
    final result = log.resultOn(day);
    final missed = result.status == DayStatus.missed;
    final showBar =
        habit.goal != null &&
        habit.type != MeasureType.abstain &&
        habit.goalPeriod == GoalPeriod.day &&
        habit.type != MeasureType.check &&
        habit.type != MeasureType.timeOfDay;

    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.page,
              Space.lg - 2,
              Space.md,
              Space.lg - 2,
            ),
            child: Row(
              children: [
                HabitIcon(habit.icon, size: _iconSize),
                const SizedBox(width: Space.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        habit.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      _Subtitle(habit: habit, log: log, day: day),
                      if (showBar && !missed) ...[
                        const SizedBox(height: Space.sm),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(1),
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(
                              end: result.status == DayStatus.over
                                  ? 1
                                  : result.progress,
                            ),
                            duration: motion(context, 260),
                            curve: easeOut,
                            builder: (_, v, _) => LinearProgressIndicator(
                              value: v,
                              minHeight: 2,
                              backgroundColor: t.line,
                              color: result.status == DayStatus.over
                                  ? t.over
                                  : t.accent,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: Space.sm),
                LogControl(habit: habit, day: day),
              ],
            ),
          ),
          Divider(indent: Space.page + _iconSize + Space.lg),
        ],
      ),
    );
  }
}

/// Tarjeta de un hábito en Hoy: icono, nombre, control de registro y, debajo,
/// el número de días cumplidos con un punto por día.
class HabitCard extends StatelessWidget {
  const HabitCard({
    super.key,
    required this.habit,
    required this.day,
    required this.onTap,
  });
  final Habit habit;
  final DateTime day;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = HabitScope.of(context);
    final t = context.tokens;
    final log = c.logOf(habit);
    return Material(
      color: t.card,
      borderRadius: Radii.cardAll,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(Space.lg),
          child: Column(
            children: [
              Row(
                children: [
                  HabitIcon(habit.icon, size: 40),
                  const SizedBox(width: Space.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          habit.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        _Subtitle(habit: habit, log: log, day: day),
                      ],
                    ),
                  ),
                  const SizedBox(width: Space.sm),
                  LogControl(habit: habit, day: day),
                ],
              ),
              const SizedBox(height: Space.lg),
              HabitDots(log: log),
            ],
          ),
        ),
      ),
    );
  }
}

class _Subtitle extends StatelessWidget {
  const _Subtitle({required this.habit, required this.log, required this.day});
  final Habit habit;
  final HabitLog log;
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall;
    if (log.canMarkMissed && log.missedOn(day)) {
      return Text('No lo hice', style: style);
    }
    if (habit.type == MeasureType.abstain) {
      return Ticking(
        builder: (_, now) => Text(
          sameDay(day, log.today)
              ? 'Sin hacerlo hace ${formatDuration(log.abstainedFor(now))}'
              : 'Mejor racha ${formatDuration(log.bestAbstained(now))}',
          style: style,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      );
    }
    final parts = <String>[];
    final g = habit.goal;
    final v = log.valueOn(day);
    final byPeriod = g != null && habit.goalPeriod != GoalPeriod.day;

    switch (habit.type) {
      case MeasureType.check:
        if (byPeriod) {
          parts.add(
            '${_n(log.currentPeriodValue)} de ${_n(g)} '
            '${habit.goalPeriod == GoalPeriod.week ? 'esta semana' : 'este mes'}',
          );
        }
      case MeasureType.rating:
        if (log.loggedOn(day)) parts.add(formatValue(habit, v));
      case MeasureType.timeOfDay:
        if (g != null) {
          parts.add(
            'Meta ${habit.goalMode == GoalMode.atMost ? 'antes de' : 'después de'} ${formatClockMinutes(g)}',
          );
        }
      default:
        if (g != null && !byPeriod) {
          final lim = habit.goalMode == GoalMode.atMost ? 'máx. ' : '';
          parts.add(
            _pair(formatValue(habit, v), '$lim${formatValue(habit, g)}'),
          );
        } else if (byPeriod) {
          parts.add(
            '${_pair(formatValue(habit, log.currentPeriodValue), formatValue(habit, g))} '
            '${habit.goalPeriod == GoalPeriod.week ? 'esta semana' : 'este mes'}',
          );
        } else if (v > 0) {
          parts.add(formatValue(habit, v));
        }
    }
    final s = log.streaks();
    if (s.current > 1) parts.add('Racha ${s.current} ${_short(s.unit)}');
    if (parts.isEmpty) parts.add(habit.type.label);
    return Text(
      parts.join('  ·  '),
      style: style,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  /// "2 km" y "3 km" → "2 / 3 km": la unidad no se repite.
  static String _pair(String a, String b) {
    final ia = a.indexOf(' '), ib = b.lastIndexOf(' ');
    if (ia > 0 && ib > 0 && a.substring(ia) == b.substring(ib)) {
      return '${a.substring(0, ia)} / $b';
    }
    return '$a / $b';
  }

  static String _short(String unit) => switch (unit) {
    'días' => 'd',
    'semanas' => 'sem',
    _ => 'm',
  };

  static String _n(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);
}

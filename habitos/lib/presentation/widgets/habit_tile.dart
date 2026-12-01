import 'package:material_ui/material_ui.dart';

import '../../application/habit_scope.dart';
import '../../core/dates.dart';
import '../../core/theme.dart';
import '../../domain/habit.dart';
import '../../domain/habit_log.dart';
import '../../domain/measure_type.dart';
import '../../domain/value_format.dart';
import 'common.dart';
import 'log_control.dart';

/// Fila de un hábito para un día: icono, nombre, avance y control de registro.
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

  @override
  Widget build(BuildContext context) {
    final c = HabitScope.of(context);
    final log = c.logOf(habit);
    final result = log.resultOn(day);
    final color = habitColor(habit.colorIndex);
    final showBar =
        habit.goal != null &&
        habit.type != MeasureType.abstain &&
        habit.goalPeriod == GoalPeriod.day &&
        habit.type != MeasureType.check &&
        habit.type != MeasureType.timeOfDay;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 12, 10),
        child: Row(
          children: [
            EmojiBadge(habit),
            const SizedBox(width: 12),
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
                  if (showBar) ...[
                    const SizedBox(height: 7),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        value: result.status == DayStatus.over
                            ? 1
                            : result.progress,
                        minHeight: 3,
                        backgroundColor: context.tokens.hairline,
                        color: result.status == DayStatus.over
                            ? overColor
                            : color,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            LogControl(habit: habit, day: day),
          ],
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
          parts.add('${formatValue(habit, v)} / $lim${formatValue(habit, g)}');
        } else if (byPeriod) {
          parts.add(
            '${formatValue(habit, log.currentPeriodValue)} / ${formatValue(habit, g)} '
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

  static String _short(String unit) => switch (unit) {
    'días' => 'd',
    'semanas' => 'sem',
    _ => 'm',
  };

  static String _n(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);
}

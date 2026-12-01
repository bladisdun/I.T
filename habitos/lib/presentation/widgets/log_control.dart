import 'package:material_ui/material_ui.dart';

import '../../application/habit_scope.dart';
import '../../core/dates.dart';
import '../../core/theme.dart';
import '../../domain/habit.dart';
import '../../domain/habit_log.dart';
import '../../domain/measure_type.dart';
import '../../domain/value_format.dart';
import 'common.dart';
import 'number_sheet.dart';

/// El control con el que se registra un hábito, según cómo se mide.
class LogControl extends StatelessWidget {
  const LogControl({super.key, required this.habit, required this.day});
  final Habit habit;
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final c = HabitScope.of(context);
    final log = c.logOf(habit);
    final color = habitColor(habit.colorIndex);
    final isToday = sameDay(day, c.today);
    final value = log.valueOn(day);

    switch (habit.type) {
      case MeasureType.check:
        return _CheckCircle(
          done: log.loggedOn(day),
          color: color,
          label: habit.name,
          onTap: () => c.toggleCheck(habit, day),
        );

      case MeasureType.count:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _RoundButton(
              icon: Icons.remove,
              tooltip: 'Quitar uno',
              onTap: value > 0 ? () => c.removeLastOn(habit, day) : null,
            ),
            SizedBox(
              width: 32,
              child: Text(
                value.toInt().toString(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            _RoundButton(
              icon: Icons.add,
              tooltip: 'Sumar uno',
              color: color,
              onTap: () => c.add(habit, day, 1),
            ),
          ],
        );

      case MeasureType.quantity:
        return _RoundButton(
          icon: Icons.add,
          tooltip: 'Registrar cantidad',
          color: color,
          onTap: () async {
            final v = await askNumber(
              context,
              title: habit.name,
              unit: habit.unit,
              quick: const [1, 5, 10],
            );
            if (v != null) c.add(habit, day, v);
          },
        );

      case MeasureType.duration:
        final start = habit.timerStart;
        if (start != null && isToday) {
          return Ticking(
            builder: (_, now) => _Pill(
              icon: Icons.stop_rounded,
              label: formatStopwatch(now.difference(start)),
              color: color,
              filled: true,
              onTap: () => c.stopTimer(habit),
            ),
          );
        }
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _RoundButton(
              icon: Icons.add,
              tooltip: 'Añadir minutos',
              onTap: () async {
                final v = await askNumber(
                  context,
                  title: habit.name,
                  unit: 'min',
                  quick: const [5, 15, 30, 60],
                );
                if (v != null) c.add(habit, day, v);
              },
            ),
            if (isToday) ...[
              const SizedBox(width: 8),
              _RoundButton(
                icon: Icons.play_arrow_rounded,
                tooltip: 'Iniciar cronómetro',
                color: color,
                onTap: () => c.startTimer(habit),
              ),
            ],
          ],
        );

      case MeasureType.abstain:
        if (!isToday) {
          final r = log.resultOn(day);
          return Text(
            r.status == DayStatus.over
                ? 'Recaída'
                : r.status == DayStatus.none
                ? ''
                : 'Limpio',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: r.status == DayStatus.over ? overColor : null,
            ),
          );
        }
        return _Pill(
          icon: Icons.replay_rounded,
          label: 'Reiniciar',
          color: color,
          onTap: () async {
            final ok = await confirm(
              context,
              title: '¿Reiniciar "${habit.name}"?',
              body:
                  'Se registra una recaída ahora y el contador vuelve a cero. '
                  'Tu mejor racha se conserva.',
              action: 'Reiniciar',
              destructive: true,
            );
            if (ok) c.relapse(habit);
          },
        );

      case MeasureType.rating:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 1; i <= 5; i++)
              Semantics(
                button: true,
                label: 'Valorar $i de 5',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => c.setSingle(habit, day, i.toDouble()),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i <= value ? color : context.tokens.hairline,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );

      case MeasureType.timeOfDay:
        final logged = log.loggedOn(day);
        return _Pill(
          icon: logged ? null : Icons.schedule,
          label: logged ? formatClockMinutes(value) : 'Registrar',
          color: color,
          filled: logged,
          onTap: () async {
            final initial = logged
                ? TimeOfDay(hour: value ~/ 60, minute: (value % 60).toInt())
                : TimeOfDay.now();
            final t = await showTimePicker(
              context: context,
              initialTime: initial,
            );
            if (t != null) {
              c.setSingle(habit, day, (t.hour * 60 + t.minute).toDouble());
            }
          },
        );
    }
  }
}

class _CheckCircle extends StatelessWidget {
  const _CheckCircle({
    required this.done,
    required this.color,
    required this.label,
    required this.onTap,
  });
  final bool done;
  final Color color;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      checked: done,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done ? color : Colors.transparent,
              border: Border.all(
                color: done
                    ? color
                    : context.tokens.muted.withValues(alpha: .5),
                width: 1.5,
              ),
            ),
            child: done
                ? const Icon(Icons.check_rounded, size: 17, color: Colors.white)
                : null,
          ),
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.onTap,
    this.color,
    this.tooltip,
  });
  final IconData icon;
  final VoidCallback? onTap;
  final Color? color;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final t = context.tokens;
    return Tooltip(
      message: tooltip ?? '',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color != null ? tint(context, color!, .14) : t.subtle,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: 20,
              color: !enabled
                  ? t.muted.withValues(alpha: .4)
                  : (color ?? t.ink),
            ),
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.color,
    required this.onTap,
    this.icon,
    this.filled = false,
  });
  final String label;
  final IconData? icon;
  final Color color;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = filled ? Colors.white : color;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Container(
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: filled ? color : tint(context, color, .14),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: fg),
                const SizedBox(width: 4),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: fg,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

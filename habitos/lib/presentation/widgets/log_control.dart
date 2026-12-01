import 'package:lucide_icons_flutter/lucide_icons.dart';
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
import 'pressable.dart';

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
              icon: LucideIcons.minus,
              label: 'Quitar uno a ${habit.name}',
              onTap: value > 0 ? () => c.removeLastOn(habit, day) : null,
            ),
            SizedBox(
              width: 28,
              child: Text(
                value.toInt().toString(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
            _RoundButton(
              icon: LucideIcons.plus,
              label: 'Sumar uno a ${habit.name}',
              color: color,
              onTap: () => c.add(habit, day, 1),
            ),
          ],
        );

      case MeasureType.quantity:
        return _RoundButton(
          icon: LucideIcons.plus,
          label: 'Registrar cantidad de ${habit.name}',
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
              icon: LucideIcons.square,
              label: formatStopwatch(now.difference(start)),
              semantics: 'Detener cronómetro de ${habit.name}',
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
              icon: LucideIcons.plus,
              label: 'Añadir minutos a ${habit.name}',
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
            if (isToday)
              _RoundButton(
                icon: LucideIcons.play,
                label: 'Iniciar cronómetro de ${habit.name}',
                color: color,
                onTap: () => c.startTimer(habit),
              ),
          ],
        );

      case MeasureType.abstain:
        if (!isToday) {
          final r = log.resultOn(day);
          return Text(
            switch (r.status) {
              DayStatus.over => 'Recaída',
              DayStatus.none => '',
              _ => 'Limpio',
            },
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: r.status == DayStatus.over ? overColor : null,
            ),
          );
        }
        return _Pill(
          icon: LucideIcons.rotateCcw,
          label: 'Reiniciar',
          semantics: 'Reiniciar contador de ${habit.name}',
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
        final logged = log.loggedOn(day);
        return _Pill(
          icon: logged ? LucideIcons.star : LucideIcons.star,
          label: logged ? '${value.toInt()} / 5' : 'Valorar',
          semantics: logged
              ? 'Valoración de ${habit.name}: ${value.toInt()} de 5. Cambiar'
              : 'Valorar ${habit.name}',
          color: color,
          filled: logged,
          onTap: () async {
            final v = await askRating(
              context,
              title: habit.name,
              current: logged ? value.toInt() : null,
            );
            if (v != null) c.setSingle(habit, day, v.toDouble());
          },
        );

      case MeasureType.timeOfDay:
        final logged = log.loggedOn(day);
        return _Pill(
          icon: logged ? null : LucideIcons.clock,
          label: logged ? formatClockMinutes(value) : 'Registrar',
          semantics: logged
              ? 'Hora de ${habit.name}: ${formatClockMinutes(value)}. Cambiar'
              : 'Registrar hora de ${habit.name}',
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
    return Pressable(
      label: label,
      checked: done,
      haptic: true,
      pressedScale: .9,
      onTap: onTap,
      child: AnimatedContainer(
        duration: motion(context, 160),
        curve: easeOut,
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: done ? color : Colors.transparent,
          border: Border.all(
            color: done ? color : context.tokens.muted.withValues(alpha: .6),
            width: 1.5,
          ),
        ),
        child: done
            ? Icon(LucideIcons.check, size: 18, color: readableOn(color))
            : null,
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.onTap,
    required this.label,
    this.color,
  });
  final IconData icon;
  final VoidCallback? onTap;
  final Color? color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final fg = onTap == null
        ? t.muted.withValues(alpha: .45)
        : (color != null ? habitInk(context, color!) : t.ink);
    return Pressable(
      label: label,
      haptic: true,
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: color != null ? tint(context, color!, .14) : t.subtle,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Icon(icon, size: 21, color: fg),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.color,
    required this.onTap,
    required this.semantics,
    this.icon,
    this.filled = false,
  });
  final String label, semantics;
  final IconData? icon;
  final Color color;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = filled ? color : tint(context, color, .14);
    final fg = filled ? readableOn(color) : habitInk(context, color);
    return Pressable(
      label: semantics,
      haptic: true,
      onTap: onTap,
      child: Container(
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 11),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(9),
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
    );
  }
}

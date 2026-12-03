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
    // El Sí/No resuelve "no lo hice" dentro de su propio círculo de tres estados.
    if (habit.type == MeasureType.check) return _primary(context);

    final c = HabitScope.of(context);
    final log = c.logOf(habit);
    if (log.canMarkMissed && log.missedOn(day)) {
      return _Pill(
        icon: LucideIcons.circleX,
        label: 'No lo hice',
        semantics: 'Quitar la marca de no hecho de ${habit.name}',
        onTap: () => c.clearMissed(habit, day),
      );
    }
    final timerRunning = habit.timerStart != null && sameDay(day, c.today);
    if (!log.canMarkMissed || log.loggedOn(day) || timerRunning) {
      return _primary(context);
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _MissButton(
          label: 'Marcar que no hice ${habit.name}',
          onTap: () => c.markMissed(habit, day),
        ),
        _primary(context),
      ],
    );
  }

  Widget _primary(BuildContext context) {
    final c = HabitScope.of(context);
    final log = c.logOf(habit);
    final isToday = sameDay(day, c.today);
    final value = log.valueOn(day);

    switch (habit.type) {
      case MeasureType.check:
        return _CheckCircle(
          state: log.missedOn(day)
              ? _CheckState.missed
              : log.loggedOn(day)
              ? _CheckState.done
              : _CheckState.pending,
          name: habit.name,
          onTap: () => c.cycleCheck(habit, day),
        );

      case MeasureType.count:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _IconButton(
              icon: LucideIcons.minus,
              label: 'Quitar uno a ${habit.name}',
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
                  fontFeatures: tabular,
                ),
              ),
            ),
            _IconButton(
              icon: LucideIcons.plus,
              label: 'Sumar uno a ${habit.name}',
              onTap: () => c.add(habit, day, 1),
            ),
          ],
        );

      case MeasureType.quantity:
        return _IconButton(
          icon: LucideIcons.plus,
          label: 'Registrar cantidad de ${habit.name}',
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
              active: true,
              onTap: () => c.stopTimer(habit),
            ),
          );
        }
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _IconButton(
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
              _IconButton(
                icon: LucideIcons.play,
                label: 'Iniciar cronómetro de ${habit.name}',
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
              color: r.status == DayStatus.over ? context.tokens.over : null,
            ),
          );
        }
        return _Pill(
          icon: LucideIcons.rotateCcw,
          label: 'Reiniciar',
          semantics: 'Reiniciar contador de ${habit.name}',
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
          icon: LucideIcons.star,
          label: logged ? '${value.toInt()} / 5' : 'Valorar',
          semantics: logged
              ? 'Valoración de ${habit.name}: ${value.toInt()} de 5. Cambiar'
              : 'Valorar ${habit.name}',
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

enum _CheckState { pending, done, missed }

class _CheckCircle extends StatelessWidget {
  const _CheckCircle({
    required this.state,
    required this.name,
    required this.onTap,
  });
  final _CheckState state;
  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final label = switch (state) {
      _CheckState.pending => 'pendiente',
      _CheckState.done => 'hecho',
      _CheckState.missed => 'no lo hice',
    };
    final done = state == _CheckState.done;
    final missed = state == _CheckState.missed;
    return Pressable(
      label: '$name, $label. Tocar para cambiar',
      checked: done,
      haptic: true,
      pressedScale: .9,
      onTap: onTap,
      child: AnimatedContainer(
        duration: motion(context, 160),
        curve: easeOut,
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: done
              ? t.accent
              : missed
              ? t.lineStrong
              : Colors.transparent,
          border: Border.all(
            color: done
                ? t.accent
                : missed
                ? t.lineStrong
                : t.lineStrong,
            width: 1.5,
          ),
        ),
        child: done
            ? Icon(LucideIcons.check, size: 18, color: readableOn(t.accent))
            : missed
            ? Icon(LucideIcons.x, size: 18, color: t.ink)
            : null,
      ),
    );
  }
}

/// Acción discreta (sin borde) para marcar "no lo hice".
class _MissButton extends StatelessWidget {
  const _MissButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      label: label,
      haptic: true,
      minSize: 44,
      onTap: onTap,
      child: Tooltip(
        message: 'No lo hice',
        child: Icon(LucideIcons.circleX, size: 20, color: context.tokens.muted),
      ),
    );
  }
}

class _IconButton extends StatelessWidget {
  const _IconButton({
    required this.icon,
    required this.onTap,
    required this.label,
  });
  final IconData icon;
  final VoidCallback? onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final enabled = onTap != null;
    return Pressable(
      label: label,
      haptic: true,
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          borderRadius: Radii.controlAll,
          border: Border.all(color: enabled ? t.lineStrong : t.line),
        ),
        child: Icon(icon, size: 18, color: enabled ? t.ink : t.lineStrong),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.onTap,
    required this.semantics,
    this.icon,
    this.active = false,
  });
  final String label, semantics;
  final IconData? icon;

  /// Estado en curso (cronómetro corriendo): lleva el color de acento.
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final fg = active ? readableOn(t.accent) : t.ink;
    return Pressable(
      label: semantics,
      haptic: true,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: Space.md),
          decoration: BoxDecoration(
            color: active ? t.accent : null,
            borderRadius: Radii.controlAll,
            border: active ? null : Border.all(color: t.lineStrong),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 15, color: fg),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: fg,
                  fontFeatures: tabular,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/habit_scope.dart';
import '../../core/dates.dart';
import '../../core/theme.dart';
import '../../domain/habit.dart';
import '../../domain/habit_log.dart';
import '../../domain/measure_type.dart';
import '../../domain/value_format.dart';
import '../form/habit_form_screen.dart';
import '../widgets/common.dart';
import '../widgets/log_control.dart';
import 'day_bars.dart';
import 'heatmap.dart';

void openHabitDetail(BuildContext context, Habit habit) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => HabitDetailScreen(habitId: habit.id!),
    ),
  );
}

class HabitDetailScreen extends StatelessWidget {
  const HabitDetailScreen({super.key, required this.habitId});
  final int habitId;

  @override
  Widget build(BuildContext context) {
    final c = HabitScope.of(context);
    final habit = c.habitById(habitId);
    if (habit == null) return const Scaffold(); // se acaba de eliminar
    final log = c.logOf(habit);
    final color = habitColor(habit.colorIndex);
    final t = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final streaks = log.streaks();
    final summary = log.summary();
    final isAbstain = habit.type == MeasureType.abstain;
    final avgLabel = switch (habit.type) {
      MeasureType.rating || MeasureType.timeOfDay => 'Promedio',
      _ => 'Por día activo',
    };

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Editar hábito',
            icon: const Icon(LucideIcons.pencil),
            onPressed: () => openHabitForm(context, habit: habit),
          ),
          IconButton(
            tooltip: 'Eliminar hábito',
            icon: const Icon(LucideIcons.trash2),
            onPressed: () async {
              final ok = await confirm(
                context,
                title: '¿Eliminar "${habit.name}"?',
                body: 'Se borran el hábito y todos sus registros. No se puede deshacer.',
                action: 'Eliminar',
                destructive: true,
              );
              if (!ok || !context.mounted) return;
              Navigator.of(context).pop();
              await c.deleteHabit(habit);
            },
          ),
        ],
      ),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          children: [
            Row(
              children: [
                EmojiBadge(habit, size: 56),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        habit.name,
                        style: textTheme.titleLarge?.copyWith(fontSize: 24),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${habit.type.label}  ·  ${goalLabel(habit)}',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (isAbstain)
              Ticking(
                builder: (_, now) => _Hero(
                  value: formatDuration(log.abstainedFor(now)),
                  caption: 'sin hacerlo',
                  color: color,
                ),
              ),
            Container(
              decoration: BoxDecoration(
                color: t.subtle,
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: [
                  Row(
                    children: [
                      if (isAbstain) ...[
                        _Stat(
                          'Mejor racha',
                          formatDuration(log.bestAbstained(DateTime.now())),
                        ),
                        _Stat('Recaídas', '${log.entries.length}'),
                      ] else ...[
                        _Stat(
                          'Racha actual',
                          '${streaks.current} ${streaks.unit}',
                        ),
                        _Stat('Mejor racha', '${streaks.best} ${streaks.unit}'),
                      ],
                      _Stat(
                        'Últimos 30 d',
                        '${(log.completionRate() * 100).round()} %',
                      ),
                    ],
                  ),
                  if (!isAbstain) ...[
                    Divider(color: t.hairline),
                    Row(
                      children: [
                        for (final s in [
                          _Stat('Días activos', '${summary.loggedDays}'),
                          if (habit.type.accumulates)
                            _Stat('Total', formatValue(habit, summary.total)),
                          if (habit.type != MeasureType.check)
                            _Stat(
                              avgLabel,
                              summary.loggedDays == 0
                                  ? '—'
                                  : formatValue(habit, summary.average),
                            ),
                        ])
                          s,
                        // Rellena hasta tres columnas para que el ancho no cambie.
                        for (
                          var i = 0;
                          i <
                              (habit.type == MeasureType.check
                                  ? 2
                                  : habit.type.accumulates
                                  ? 0
                                  : 1);
                          i++
                        )
                          const Expanded(child: SizedBox()),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text('Registrar hoy', style: textTheme.titleMedium),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Text(
                    formatTodayLine(c.logOf(habit), c.today),
                    style: textTheme.bodySmall,
                  ),
                ),
                LogControl(habit: habit, day: c.today),
              ],
            ),
            const SizedBox(height: 20),
            Text('Últimas 18 semanas', style: textTheme.titleMedium),
            const SizedBox(height: 12),
            Heatmap(log: log, color: color),
            if (!isAbstain) ...[
              const SizedBox(height: 28),
              Text('Últimos 30 días', style: textTheme.titleMedium),
              const SizedBox(height: 12),
              DayBars(log: log, color: color),
            ],
            const SizedBox(height: 28),
            Text(
              isAbstain ? 'Recaídas' : 'Historial',
              style: textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            if (log.entries.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  isAbstain
                      ? 'Sin recaídas desde que empezaste.'
                      : 'Todavía no hay registros.',
                  style: textTheme.bodySmall,
                ),
              ),
            for (final e in log.entries.take(40))
              Row(
                children: [
                  SizedBox(
                    width: 92,
                    child: Text(
                      '${shortDate(e.at)}, ${clock(e.at)}',
                      style: textTheme.bodySmall,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      isAbstain ? 'Recaída' : formatValue(habit, e.value),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Eliminar registro',
                    iconSize: 18,
                    color: t.muted,
                    icon: const Icon(LucideIcons.x),
                    onPressed: () {
                      c.removeEntry(e);
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            duration: const Duration(seconds: 6),
                            content: const Text('Registro eliminado'),
                            action: SnackBarAction(
                              label: 'Deshacer',
                              onPressed: () => c.restoreEntry(e),
                            ),
                          ),
                        );
                    },
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

String formatTodayLine(HabitLog log, DateTime today) {
  final h = log.habit;
  if (h.type == MeasureType.abstain) return 'Reinicia el contador si recaes.';
  if (!log.loggedOn(today)) return 'Aún sin registro hoy.';
  return 'Hoy: ${formatValue(h, log.valueOn(today))}';
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.value,
    required this.caption,
    required this.color,
  });
  final String value, caption;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
      decoration: BoxDecoration(
        color: tint(context, color, .12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.8,
              color: habitInk(context, color),
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(caption, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);
  final String label, value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 4),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

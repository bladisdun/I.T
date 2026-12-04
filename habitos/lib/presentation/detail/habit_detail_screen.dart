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
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final streaks = log.streaks();
    final summary = log.summary();
    final isAbstain = habit.type == MeasureType.abstain;
    final avgLabel = switch (habit.type) {
      MeasureType.rating || MeasureType.timeOfDay => 'Promedio',
      _ => 'Por día activo',
    };

    final topStats = isAbstain
        ? [
            ('Mejor racha', formatDuration(log.bestAbstained(DateTime.now()))),
            ('Recaídas', '${log.entries.length}'),
            ('Últimos 30 d', '${(log.completionRate() * 100).round()} %'),
          ]
        : [
            ('Racha actual', _count(streaks.current, streaks.unit)),
            ('Mejor racha', _count(streaks.best, streaks.unit)),
            ('Últimos 30 d', '${(log.completionRate() * 100).round()} %'),
          ];
    final bottomStats = [
      ('Días activos', '${summary.loggedDays}'),
      if (habit.type.accumulates) ('Total', formatValue(habit, summary.total)),
      if (habit.type != MeasureType.check)
        (
          avgLabel,
          summary.loggedDays == 0 ? '—' : formatValue(habit, summary.average),
        ),
      if (log.canMarkMissed) ('Sin hacer', '${log.missedCount}'),
    ];

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Editar hábito',
            icon: const Icon(LucideIcons.pencil, size: 20),
            onPressed: () => openHabitForm(context, habit: habit),
          ),
          IconButton(
            tooltip: 'Eliminar hábito',
            icon: const Icon(LucideIcons.trash2, size: 20),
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
          const SizedBox(width: Space.xs),
        ],
      ),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            Space.lg,
            Space.sm,
            Space.lg,
            Space.xxl,
          ),
          children: [
            Row(
              children: [
                HabitIcon(habit.icon, size: 56, onCanvas: true),
                const SizedBox(width: Space.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        habit.name,
                        style: text.titleLarge?.copyWith(
                          fontSize: 26,
                          letterSpacing: -0.8,
                        ),
                      ),
                      const SizedBox(height: Space.xs),
                      Text(
                        '${habit.type.label}  ·  ${goalLabel(habit)}',
                        style: text.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: Space.xl),
            if (isAbstain)
              Ticking(
                builder: (_, now) => Padding(
                  padding: const EdgeInsets.only(bottom: Space.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        formatDuration(log.abstainedFor(now)),
                        style: TextStyle(
                          fontFamily: 'InterDisplay',
                          fontSize: 44,
                          height: 1.05,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -1.6,
                          fontFeatures: tabular,
                          color: t.accent,
                        ),
                      ),
                      const SizedBox(height: Space.xs),
                      Text('sin hacerlo', style: text.bodySmall),
                    ],
                  ),
                ),
              ),
            _StatGrid(
              rows: [
                topStats,
                if (!isAbstain)
                  for (var i = 0; i < bottomStats.length; i += 3)
                    bottomStats.sublist(
                      i,
                      (i + 3).clamp(0, bottomStats.length),
                    ),
              ],
            ),
            const SizedBox(height: Space.md),
            _Section(
              title: 'Registrar hoy',
              trailing: LogControl(habit: habit, day: c.today),
              child: Text(formatTodayLine(log, c.today), style: text.bodySmall),
            ),
            const SizedBox(height: Space.md),
            _Section(
              title: 'Últimas 16 semanas',
              child: Heatmap(log: log),
            ),
            if (!isAbstain) ...[
              const SizedBox(height: Space.md),
              _Section(
                title: 'Últimos 30 días',
                child: DayBars(log: log),
              ),
            ],
            const SizedBox(height: Space.md),
            _Section(
              title: isAbstain ? 'Recaídas' : 'Historial',
              child: log.entries.isEmpty
                  ? Text(
                      isAbstain
                          ? 'Sin recaídas desde que empezaste.'
                          : 'Todavía no hay registros.',
                      style: text.bodySmall,
                    )
                  : Column(
                      children: [
                        for (final e in log.entries.take(40))
                          _HistoryRow(habit: habit, entry: e),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "1 día", "3 días" (singular cuando es 1).
String _count(int n, String unit) {
  const singular = {'días': 'día', 'semanas': 'semana', 'meses': 'mes'};
  return '$n ${n == 1 ? singular[unit] ?? unit : unit}';
}

String formatTodayLine(HabitLog log, DateTime today) {
  final h = log.habit;
  if (h.type == MeasureType.abstain) return 'Reinicia el contador si recaes.';
  if (log.canMarkMissed && log.missedOn(today)) {
    return 'Marcado como no hecho hoy.';
  }
  if (!log.loggedOn(today)) return 'Aún sin registro hoy.';
  return 'Hoy: ${formatValue(h, log.valueOn(today))}';
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, this.trailing});
  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: text.titleMedium)),
              ?trailing,
            ],
          ),
          const SizedBox(height: Space.md),
          child,
        ],
      ),
    );
  }
}

/// Tarjeta blanca sobre el lienzo gris.
class _Card extends StatelessWidget {
  const _Card({
    required this.child,
    this.padding = const EdgeInsets.all(Space.xl - 4),
  });
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: context.tokens.card,
      borderRadius: Radii.cardAll,
    ),
    child: child,
  );
}

/// Cifras clave en rejilla separada por líneas finas (sin tarjeta de relleno).
class _StatGrid extends StatelessWidget {
  const _StatGrid({required this.rows});
  final List<List<(String, String)>> rows;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return _Card(
      padding: const EdgeInsets.symmetric(horizontal: Space.xl - 4),
      child: Column(
        children: [
          for (var r = 0; r < rows.length; r++) ...[
            if (r > 0) Divider(color: t.line),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < 3; i++) ...[
                    if (i > 0 && i < rows[r].length)
                      VerticalDivider(color: t.line, width: 1),
                    if (i > 0 && i >= rows[r].length) const SizedBox(width: 1),
                    Expanded(
                      child: i < rows[r].length
                          ? _Stat(rows[r][i].$1, rows[r][i].$2, first: i == 0)
                          : const SizedBox(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value, {required this.first});
  final String label, value;
  final bool first;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        first ? 0 : Space.md,
        Space.lg,
        Space.sm,
        Space.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: Space.xs),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.4,
                fontFeatures: tabular,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.habit, required this.entry});
  final Habit habit;
  final Entry entry;

  @override
  Widget build(BuildContext context) {
    final c = HabitScope.read(context);
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: t.line)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 104,
            child: Text(
              '${shortDate(entry.at)}, ${clock(entry.at)}',
              style: text.bodySmall?.copyWith(fontFeatures: tabular),
            ),
          ),
          Expanded(
            child: Text(
              habit.type == MeasureType.abstain
                  ? 'Recaída'
                  : formatValue(habit, entry.value),
              style: text.bodyMedium?.copyWith(fontFeatures: tabular),
            ),
          ),
          IconButton(
            tooltip: 'Eliminar registro',
            iconSize: 18,
            color: t.muted,
            icon: const Icon(LucideIcons.x),
            onPressed: () {
              c.removeEntry(entry);
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    duration: const Duration(seconds: 6),
                    content: const Text('Registro eliminado'),
                    action: SnackBarAction(
                      label: 'Deshacer',
                      onPressed: () => c.restoreEntry(entry),
                    ),
                  ),
                );
            },
          ),
        ],
      ),
    );
  }
}

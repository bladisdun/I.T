import 'package:material_ui/material_ui.dart';

import '../../application/habit_scope.dart';
import '../../core/dates.dart';
import '../../core/habit_icons.dart';
import '../../core/theme.dart';
import '../../domain/habit.dart';
import '../../domain/habit_log.dart';
import '../../domain/measure_type.dart';
import '../../domain/value_format.dart';
import '../widgets/cell_style.dart';
import '../widgets/common.dart';
import '../widgets/day_sheet.dart';
import '../widgets/pressable.dart';

/// Calendario mensual: de todos los hábitos a la vez o de uno en concreto.
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime? _month;
  int? _habitId; // null = todos

  @override
  Widget build(BuildContext context) {
    final c = HabitScope.of(context);
    final month = _month ?? startOfMonth(c.today);
    final selected = _habitId == null ? null : c.habitById(_habitId!);
    final lead = month.weekday - 1;
    final total = ((lead + daysInMonth(month) + 6) ~/ 7) * 7;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.only(bottom: Space.xl),
        children: [
          const PageHeader(title: 'Calendario'),
          if (c.isEmpty)
            Padding(
              padding: const EdgeInsets.all(Space.page),
              child: Text(
                'Cuando crees hábitos, aquí verás tu mes completo.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            )
          else ...[
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: Space.lg),
                children: [
                  _FilterChip(
                    label: 'Todos',
                    selected: _habitId == null,
                    onTap: () => setState(() => _habitId = null),
                  ),
                  for (final h in c.habits)
                    _FilterChip(
                      label: h.name,
                      icon: habitIconData(h.icon),
                      selected: _habitId == h.id,
                      onTap: () => setState(() => _habitId = h.id),
                    ),
                ],
              ),
            ),
            const SizedBox(height: Space.sm),
            MonthHeader(
              month: month,
              onChanged: (m) => setState(() => _month = m),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.md,
                Space.sm,
                Space.md,
                0,
              ),
              child: Row(
                children: [
                  for (final w in weekdayInitials)
                    Expanded(
                      child: Center(
                        child: Text(
                          w,
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.md,
                Space.xs,
                Space.md,
                0,
              ),
              child: GridView.count(
                crossAxisCount: 7,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: .86,
                children: [
                  for (var i = 0; i < total; i++)
                    if (i < lead || i - lead >= daysInMonth(month))
                      const SizedBox.shrink()
                    else
                      capTextScale(
                        _DayCell(
                          day: DateTime(month.year, month.month, i - lead + 1),
                          habit: selected,
                        ),
                      ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.page,
                Space.xl,
                Space.page,
                0,
              ),
              child: _MonthSummary(habit: selected, month: month),
            ),
          ],
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });
  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final fg = selected ? t.bg : t.ink;
    return Pressable(
      selected: selected,
      label: label,
      onTap: onTap,
      child: Container(
        height: 36,
        margin: const EdgeInsets.only(right: Space.xs),
        padding: const EdgeInsets.symmetric(horizontal: Space.md),
        decoration: BoxDecoration(
          color: selected ? t.ink : null,
          borderRadius: Radii.controlAll,
          border: selected ? null : Border.all(color: t.lineStrong),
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
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({required this.day, required this.habit});
  final DateTime day;
  final Habit? habit; // null = todos

  @override
  Widget build(BuildContext context) {
    final c = HabitScope.of(context);
    final t = context.tokens;
    final isToday = sameDay(day, c.today);
    final future = day.isAfter(c.today);
    var summary = longDate(day);
    CellStyle style;
    Widget? body;

    if (habit != null) {
      final log = c.logOf(habit!);
      final r = log.resultOn(day);
      style = CellStyle.of(context, r);
      if (r.status == DayStatus.missed) {
        body = Text(
          '×',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: style.ink,
          ),
        );
        summary += ', ${habit!.name}: no lo hice';
      } else if (log.loggedOn(day)) {
        body = FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            formatCell(habit!, log.valueOn(day)),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              fontFeatures: tabular,
              color: style.ink,
            ),
          ),
        );
        summary +=
            ', ${habit!.name}: ${habit!.type == MeasureType.abstain ? 'recaída' : formatValue(habit!, log.valueOn(day))}';
      } else if (r.status != DayStatus.none) {
        summary += ', ${habit!.name}: sin registro';
      }
    } else {
      // Todos: la intensidad es la fracción de hábitos cumplidos ese día.
      final active = [
        for (final h in c.habits)
          if (c.logOf(h).isTracked(day)) h,
      ];
      final done = [
        for (final h in active)
          if (c.logOf(h).resultOn(day).done && c.logOf(h).loggedOn(day)) h,
      ];
      if (active.isEmpty) {
        style = CellStyle(ink: t.muted);
      } else {
        final f = done.length / active.length;
        style = f == 0
            ? CellStyle(fill: t.subtle, ink: t.muted)
            : f == 1
            ? CellStyle(fill: t.accent, ink: readableOn(t.accent))
            : CellStyle(fill: accentTint(context, .14 + .42 * f), ink: t.ink);
        summary += ': ${done.length} de ${active.length} hábitos cumplidos';
        body = Text(
          '${done.length}/${active.length}',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            fontFeatures: tabular,
            color: style.ink,
          ),
        );
      }
    }

    return Pressable(
      minSize: 48,
      expand: true,
      pressedScale: .94,
      label: summary,
      onTap: future
          ? null
          : () =>
                showDaySheet(context, day, habit != null ? [habit!] : c.habits),
      child: Container(
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: style.fill,
          borderRadius: Radii.controlAll,
          border: style.border != null
              ? Border.all(color: style.border!, width: 1.5)
              : (isToday ? Border.all(color: t.ink, width: 1.5) : null),
        ),
        padding: const EdgeInsets.all(Space.xs),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${day.day}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isToday ? FontWeight.w600 : FontWeight.w500,
                    fontFeatures: tabular,
                    color: future
                        ? t.muted.withValues(alpha: .6)
                        : (style.fill != null && style.fill != t.subtle
                              ? style.ink
                              : t.ink),
                  ),
                ),
                if (body != null) ...[const SizedBox(height: 2), body],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MonthSummary extends StatelessWidget {
  const _MonthSummary({required this.habit, required this.month});
  final Habit? habit;
  final DateTime month;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall
        ?.copyWith(fontSize: 13.5);
    final h = habit;
    if (h == null) {
      return Text('Toca un día para ver y editar sus registros.', style: style);
    }
    final log = HabitScope.of(context).logOf(h);
    var done = 0, tracked = 0;
    for (var i = 1; i <= daysInMonth(month); i++) {
      final d = DateTime(month.year, month.month, i);
      if (!log.isTracked(d)) continue;
      tracked++;
      if (log.dayDone(d)) done++;
    }
    return Text(
      tracked == 0
          ? 'Este mes no tiene datos.'
          : '$done de $tracked días cumplidos en ${monthTitle(month)}.',
      style: style,
    );
  }
}

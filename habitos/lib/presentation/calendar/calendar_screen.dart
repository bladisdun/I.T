import 'package:material_ui/material_ui.dart';

import '../../application/habit_scope.dart';
import '../../core/dates.dart';
import '../../core/habit_icons.dart';
import '../../core/theme.dart';
import '../../domain/habit.dart';
import '../../domain/habit_log.dart';
import '../../domain/measure_type.dart';
import '../../domain/value_format.dart';
import '../detail/heatmap.dart';
import '../widgets/cell_style.dart';
import '../widgets/common.dart';
import '../widgets/day_sheet.dart';
import '../widgets/floating_nav.dart';
import '../widgets/pressable.dart';

/// Calendario mensual en puntos: de todos los hábitos a la vez o de uno en concreto.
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
    final t = context.tokens;
    final month = _month ?? startOfMonth(c.today);
    final selected = _habitId == null ? null : c.habitById(_habitId!);
    final lead = month.weekday - 1;
    final total = ((lead + daysInMonth(month) + 6) ~/ 7) * 7;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.only(bottom: floatingNavInset),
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
            const SizedBox(height: Space.sm),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: Space.sm),
              padding: const EdgeInsets.fromLTRB(
                Space.xs,
                Space.lg,
                Space.xs,
                Space.sm,
              ),
              decoration: BoxDecoration(
                color: t.card,
                borderRadius: Radii.cardAll,
              ),
              child: Column(
                children: [
                  Row(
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
                  const SizedBox(height: Space.xs),
                  GridView.count(
                    crossAxisCount: 7,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 1,
                    children: [
                      for (var i = 0; i < total; i++)
                        if (i < lead || i - lead >= daysInMonth(month))
                          const SizedBox.shrink()
                        else
                          capTextScale(
                            _DayCell(
                              day: DateTime(
                                month.year,
                                month.month,
                                i - lead + 1,
                              ),
                              habit: selected,
                            ),
                          ),
                    ],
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _MonthSummary(habit: selected, month: month),
                  const SizedBox(height: Space.lg),
                  const DotLegend(),
                ],
              ),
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
    final fg = selected ? t.onInk : t.ink;
    return Pressable(
      selected: selected,
      label: label,
      onTap: onTap,
      child: Container(
        height: 38,
        margin: const EdgeInsets.only(right: Space.xs),
        padding: const EdgeInsets.symmetric(horizontal: Space.lg - 2),
        decoration: BoxDecoration(
          color: selected ? t.ink : t.card,
          borderRadius: Radii.controlAll,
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
    final isToday = sameDay(day, c.today);
    final future = day.isAfter(c.today);
    var summary = longDate(day);
    late DayResult result;

    if (habit != null) {
      final log = c.logOf(habit!);
      result = log.resultOn(day);
      if (result.status == DayStatus.missed) {
        summary += ', ${habit!.name}: no lo hice';
      } else if (log.loggedOn(day)) {
        summary +=
            ', ${habit!.name}: ${habit!.type == MeasureType.abstain ? 'recaída' : formatValue(habit!, log.valueOn(day))}';
      } else if (result.status != DayStatus.none) {
        summary += ', ${habit!.name}: sin registro';
      }
    } else {
      // Todos: la intensidad del punto es la fracción de hábitos cumplidos ese día.
      final active = [
        for (final h in c.habits)
          if (c.logOf(h).isTracked(day)) h,
      ];
      final done = [
        for (final h in active)
          if (c.logOf(h).resultOn(day).done && c.logOf(h).loggedOn(day)) h,
      ];
      if (active.isEmpty) {
        result = const DayResult(DayStatus.none);
      } else {
        final f = done.length / active.length;
        result = f == 0
            ? const DayResult(DayStatus.empty)
            : f == 1
            ? const DayResult(DayStatus.done, 1)
            : DayResult(DayStatus.partial, f);
        summary += ': ${done.length} de ${active.length} hábitos cumplidos';
      }
    }

    final style = CellStyle.of(context, result);
    return Pressable(
      minSize: 44,
      expand: true,
      pressedScale: .92,
      label: summary,
      onTap: future
          ? null
          : () =>
                showDaySheet(context, day, habit != null ? [habit!] : c.habits),
      child: Center(
        child: DayDot(
          result: result,
          size: 34,
          isToday: isToday,
          child: Text(
            '${day.day}',
            style: TextStyle(
              fontSize: 13,
              fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
              fontFeatures: tabular,
              color: style.ink,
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

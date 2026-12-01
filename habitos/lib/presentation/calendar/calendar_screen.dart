import 'package:material_ui/material_ui.dart';

import '../../application/habit_scope.dart';
import '../../core/dates.dart';
import '../../core/theme.dart';
import '../../domain/habit.dart';
import '../../domain/habit_log.dart';
import '../../domain/measure_type.dart';
import '../../domain/value_format.dart';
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
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          const PageHeader(title: 'Calendario'),
          if (c.isEmpty)
            Padding(
              padding: const EdgeInsets.all(20),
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
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _FilterChip(
                    label: 'Todos',
                    selected: _habitId == null,
                    onTap: () => setState(() => _habitId = null),
                  ),
                  for (final h in c.habits)
                    _FilterChip(
                      label: '${h.emoji} ${h.name}',
                      selected: _habitId == h.id,
                      onTap: () => setState(() => _habitId = h.id),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            MonthHeader(
              month: month,
              onChanged: (m) => setState(() => _month = m),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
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
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
              child: GridView.count(
                crossAxisCount: 7,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 0,
                crossAxisSpacing: 0,
                childAspectRatio: .92,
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
            if (selected != null) _MonthSummary(habit: selected, month: month),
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
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Pressable(
      selected: selected,
      label: label,
      onTap: onTap,
      child: Container(
        height: 36,
        margin: const EdgeInsets.only(right: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? t.ink : t.subtle,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
            color: selected ? t.bg : t.ink,
          ),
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

    Color? bg;
    Widget? body;
    var summary = longDate(day);

    if (habit != null) {
      final log = c.logOf(habit!);
      final r = log.resultOn(day);
      final color = habitColor(habit!.colorIndex);
      bg = switch (r.status) {
        DayStatus.none => null,
        DayStatus.empty => t.subtle,
        DayStatus.over => tint(context, overColor, .9),
        _ =>
          r.progress == 0
              ? t.subtle
              : tint(context, color, .2 + .75 * r.progress),
      };
      if (log.loggedOn(day)) {
        body = FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            formatCell(habit!, log.valueOn(day)),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: readableOn(bg ?? t.bg),
            ),
          ),
        );
        summary +=
            ', ${habit!.name}: ${habit!.type == MeasureType.abstain ? 'recaída' : formatValue(habit!, log.valueOn(day))}';
      } else if (r.status != DayStatus.none) {
        summary += ', ${habit!.name}: sin registro';
      }
    } else {
      final active = [
        for (final h in c.habits)
          if (c.logOf(h).isTracked(day)) h,
      ];
      final done = [
        for (final h in active)
          if (c.logOf(h).resultOn(day).done && c.logOf(h).loggedOn(day)) h,
      ];
      bg = active.isEmpty ? null : t.subtle;
      if (active.isNotEmpty) {
        summary += ': ${done.length} de ${active.length} hábitos cumplidos';
      }
      body = Wrap(
        alignment: WrapAlignment.center,
        spacing: 2,
        runSpacing: 2,
        children: [
          for (final h in done.take(6))
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: habitColor(h.colorIndex),
                shape: BoxShape.circle,
              ),
            ),
        ],
      );
    }

    final numberColor = bg != null && habit != null
        ? readableOn(bg)
        : (future ? t.muted.withValues(alpha: .6) : t.ink);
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
          color: bg,
          borderRadius: BorderRadius.circular(10),
          border: isToday ? Border.all(color: t.ink, width: 1.5) : null,
        ),
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
        child: Column(
          children: [
            Text(
              '${day.day}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: numberColor,
              ),
            ),
            const Spacer(),
            ?body,
            const Spacer(),
          ],
        ),
      ),
    );
  }
}

class _MonthSummary extends StatelessWidget {
  const _MonthSummary({required this.habit, required this.month});
  final Habit habit;
  final DateTime month;

  @override
  Widget build(BuildContext context) {
    final log = HabitScope.of(context).logOf(habit);
    var done = 0, tracked = 0;
    for (var i = 1; i <= daysInMonth(month); i++) {
      final d = DateTime(month.year, month.month, i);
      if (!log.isTracked(d)) continue;
      tracked++;
      if (log.dayDone(d)) done++;
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Text(
        tracked == 0
            ? 'Este mes no tiene datos.'
            : '$done de $tracked días cumplidos en ${monthTitle(month)}.',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 13.5),
      ),
    );
  }
}

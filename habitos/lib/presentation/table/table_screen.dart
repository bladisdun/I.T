import 'package:material_ui/material_ui.dart';

import '../../application/habit_scope.dart';
import '../../core/dates.dart';
import '../../core/theme.dart';
import '../../domain/habit.dart';
import '../../domain/habit_log.dart';
import '../../domain/measure_type.dart';
import '../../domain/value_format.dart';
import '../detail/habit_detail_screen.dart';
import '../widgets/common.dart';
import '../widgets/day_sheet.dart';
import '../widgets/pressable.dart';

const _cell = 48.0;
const _nameWidth = 140.0;
const _rowHeight = 52.0;

/// Vista de tabla: hábitos en filas, días del mes en columnas.
class TableScreen extends StatefulWidget {
  const TableScreen({super.key});

  @override
  State<TableScreen> createState() => _TableScreenState();
}

class _TableScreenState extends State<TableScreen> {
  DateTime? _month;
  final _scroll = ScrollController();
  bool _scrolled = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToToday(DateTime today) {
    if (_scrolled) return;
    _scrolled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      final target = ((today.day - 3) * _cell).clamp(
        0.0,
        _scroll.position.maxScrollExtent,
      );
      _scroll.jumpTo(target);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = HabitScope.of(context);
    final month = _month ?? startOfMonth(c.today);
    final days = [
      for (var i = 1; i <= daysInMonth(month); i++)
        DateTime(month.year, month.month, i),
    ];
    final t = context.tokens;
    if (sameDay(startOfMonth(c.today), month)) _scrollToToday(c.today);

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageHeader(title: 'Tabla'),
          MonthHeader(
            month: month,
            onChanged: (m) => setState(() {
              _month = m;
              _scrolled = true;
              if (_scroll.hasClients) _scroll.jumpTo(0);
            }),
          ),
          const SizedBox(height: 8),
          if (c.isEmpty)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Cuando crees hábitos, aquí verás todos tus días de un vistazo.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            )
          else
            Expanded(
              child: SingleChildScrollView(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Columna fija con los nombres.
                    Column(
                      children: [
                        const SizedBox(height: _rowHeight),
                        for (final h in c.habits) _NameCell(habit: h),
                      ],
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        controller: _scroll,
                        scrollDirection: Axis.horizontal,
                        child: Column(
                          children: [
                            Row(
                              children: [
                                for (final d in days)
                                  capTextScale(
                                    _HeaderCell(day: d, today: c.today),
                                  ),
                              ],
                            ),
                            for (final h in c.habits)
                              Container(
                                decoration: BoxDecoration(
                                  border: Border(
                                    top: BorderSide(color: t.hairline),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    for (final d in days)
                                      capTextScale(_DataCell(habit: h, day: d)),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _NameCell extends StatelessWidget {
  const _NameCell({required this.habit});
  final Habit habit;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => openHabitDetail(context, habit),
      child: Container(
        width: _nameWidth,
        height: _rowHeight,
        padding: const EdgeInsets.only(left: 20, right: 8),
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: context.tokens.hairline),
            right: BorderSide(color: context.tokens.hairline),
          ),
        ),
        child: Row(
          children: [
            Text(habit.emoji, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                habit.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  const _HeaderCell({required this.day, required this.today});
  final DateTime day, today;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final isToday = sameDay(day, today);
    return SizedBox(
      width: _cell,
      height: _rowHeight,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            weekdayInitials[day.weekday - 1],
            style: TextStyle(fontSize: 12, color: t.muted),
          ),
          const SizedBox(height: 2),
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isToday ? t.ink : null,
              shape: BoxShape.circle,
            ),
            child: Text(
              '${day.day}',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: isToday ? t.bg : t.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DataCell extends StatelessWidget {
  const _DataCell({required this.habit, required this.day});
  final Habit habit;
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final c = HabitScope.of(context);
    final log = c.logOf(habit);
    final r = log.resultOn(day);
    final t = context.tokens;
    final color = habitColor(habit.colorIndex);
    if (r.status == DayStatus.none) {
      return const SizedBox(width: _cell, height: _rowHeight);
    }

    final bg = switch (r.status) {
      DayStatus.empty => t.subtle,
      DayStatus.over => tint(context, overColor, .9),
      _ =>
        r.progress == 0
            ? t.subtle
            : tint(context, color, .2 + .75 * r.progress),
    };
    final logged = log.loggedOn(day);
    final value = !logged
        ? 'sin registro'
        : habit.type == MeasureType.abstain
        ? 'recaída'
        : formatValue(habit, log.valueOn(day));
    final state = switch (r.status) {
      DayStatus.done => 'cumplido',
      DayStatus.partial => 'parcial',
      DayStatus.over => 'te pasaste',
      _ => '',
    };
    return Pressable(
      minSize: _cell,
      label:
          '${longDate(day)}, ${habit.name}: $value${state.isEmpty ? '' : ', $state'}',
      onTap: () => showDaySheet(context, day, [habit]),
      child: SizedBox(
        width: _cell,
        height: _rowHeight,
        child: Center(
          child: Container(
            width: _cell - 8,
            height: _cell - 8,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(9),
            ),
            child: logged
                ? FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Text(
                        formatCell(habit, log.valueOn(day)),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: readableOn(bg),
                        ),
                      ),
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}

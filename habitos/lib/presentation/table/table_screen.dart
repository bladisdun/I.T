import 'package:material_ui/material_ui.dart';

import '../../application/habit_scope.dart';
import '../../core/dates.dart';
import '../../core/habit_icons.dart';
import '../../core/theme.dart';
import '../../domain/habit.dart';
import '../../domain/habit_log.dart';
import '../../domain/measure_type.dart';
import '../../domain/value_format.dart';
import '../detail/habit_detail_screen.dart';
import '../widgets/cell_style.dart';
import '../widgets/common.dart';
import '../widgets/day_sheet.dart';
import '../widgets/floating_nav.dart';
import '../widgets/pressable.dart';

const _slot = 48.0; // ancho de una columna de día
const _box = 38.0; // tamaño visible de una celda
const _rowHeight = 60.0;
const _headerHeight = 62.0;
const _nameWidth = 156.0;

/// Tabla: hábitos en filas, días del mes en columnas. La columna de nombres
/// queda fija; los días se desplazan en horizontal.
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
      final target = ((today.day - 3) * _slot).clamp(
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
          const SizedBox(height: Space.sm),
          if (c.isEmpty)
            Padding(
              padding: const EdgeInsets.all(Space.page),
              child: Text(
                'Cuando crees hábitos, aquí verás todos tus días de un vistazo.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            )
          else
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: floatingNavInset),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: Space.lg),
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: t.card,
                    borderRadius: Radii.cardAll,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Columna fija: icono, nombre y días cumplidos del mes.
                      Container(
                        width: _nameWidth,
                        decoration: BoxDecoration(
                          border: Border(right: BorderSide(color: t.line)),
                        ),
                        child: Column(
                          children: [
                            const SizedBox(height: _headerHeight),
                            for (final h in c.habits)
                              capTextScale(_NameCell(habit: h, month: month)),
                          ],
                        ),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          controller: _scroll,
                          scrollDirection: Axis.horizontal,
                          child: Column(
                            children: [
                              capTextScale(
                                Row(
                                  children: [
                                    for (final d in days)
                                      _HeaderCell(day: d, today: c.today),
                                  ],
                                ),
                              ),
                              for (final h in c.habits)
                                Container(
                                  decoration: BoxDecoration(
                                    border: Border(
                                      top: BorderSide(color: t.line),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      for (final d in days)
                                        capTextScale(
                                          _DataCell(habit: h, day: d),
                                        ),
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
            ),
        ],
      ),
    );
  }
}

class _NameCell extends StatelessWidget {
  const _NameCell({required this.habit, required this.month});
  final Habit habit;
  final DateTime month;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final log = HabitScope.of(context).logOf(habit);
    var done = 0, tracked = 0;
    for (var i = 1; i <= daysInMonth(month); i++) {
      final d = DateTime(month.year, month.month, i);
      if (!log.isTracked(d)) continue;
      tracked++;
      if (log.dayDone(d)) done++;
    }
    return Pressable(
      expand: true,
      minSize: _rowHeight,
      label:
          '${habit.name}, ${tracked == 0 ? 'sin datos' : '$done de $tracked días'}. Ver detalle',
      onTap: () => openHabitDetail(context, habit),
      child: Container(
        height: _rowHeight,
        padding: const EdgeInsets.only(left: Space.page, right: Space.md),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: t.line)),
        ),
        child: Row(
          children: [
            Icon(habitIconData(habit.icon), size: 18, color: t.ink),
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    habit.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (tracked > 0)
                    Text(
                      '$done/$tracked',
                      style: TextStyle(
                        fontSize: 12,
                        color: t.muted,
                        fontFeatures: tabular,
                      ),
                    ),
                ],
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
      width: _slot,
      height: _headerHeight,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            weekdayInitials[day.weekday - 1],
            style: TextStyle(fontSize: 12, color: isToday ? t.ink : t.muted),
          ),
          const SizedBox(height: 2),
          Text(
            '${day.day}',
            style: TextStyle(
              fontSize: 14,
              fontWeight: isToday ? FontWeight.w600 : FontWeight.w500,
              fontFeatures: tabular,
              color: isToday ? t.ink : t.muted,
            ),
          ),
          const SizedBox(height: 4),
          // El día de hoy se marca con una línea, no con otro color de relleno.
          Container(
            width: 16,
            height: 2,
            color: isToday ? t.ink : Colors.transparent,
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
    final log = HabitScope.of(context).logOf(habit);
    final r = log.resultOn(day);
    if (r.status == DayStatus.none) {
      return const SizedBox(width: _slot, height: _rowHeight);
    }
    final style = CellStyle.of(context, r);
    final logged = log.loggedOn(day);
    final missed = r.status == DayStatus.missed;
    final value = missed
        ? 'no lo hice'
        : !logged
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
      minSize: _slot,
      label:
          '${longDate(day)}, ${habit.name}: $value${state.isEmpty ? '' : ', $state'}',
      onTap: () => showDaySheet(context, day, [habit]),
      child: SizedBox(
        width: _slot,
        height: _rowHeight,
        child: Center(
          child: Container(
            width: _box,
            height: _box,
            alignment: Alignment.center,
            decoration: style.decoration(),
            child: missed
                ? Text(
                    '×',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: style.ink,
                    ),
                  )
                : logged
                ? FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Text(
                        formatCell(habit, log.valueOn(day)),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          fontFeatures: tabular,
                          color: style.ink,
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

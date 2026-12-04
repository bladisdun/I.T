import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../core/theme.dart';
import '../../domain/habit_log.dart';
import '../widgets/cell_style.dart';
import '../widgets/common.dart';

/// Matriz de puntos: una columna por semana, una fila por día de la semana.
class Heatmap extends StatelessWidget {
  const Heatmap({super.key, required this.log, this.weeks = 16});
  final HabitLog log;
  final int weeks;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label:
          'Puntos de las últimas $weeks semanas: ${_doneInWindow()} días cumplidos',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _grid(context),
            const SizedBox(height: Space.lg),
            const DotLegend(),
          ],
        ),
      ),
    );
  }

  int _doneInWindow() {
    var n = 0;
    for (var i = 0; i < weeks * 7; i++) {
      final d = addDays(log.today, -i);
      if (log.isTracked(d) && log.dayDone(d)) n++;
    }
    return n;
  }

  Widget _grid(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final size = (box.maxWidth / weeks - 8).clamp(6.0, 14.0);
        final firstMonday = addDays(startOfWeek(log.today), -7 * (weeks - 1));
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var w = 0; w < weeks; w++)
              Column(
                children: [
                  for (var d = 0; d < 7; d++)
                    Builder(
                      builder: (_) {
                        final day = addDays(firstMonday, w * 7 + d);
                        return DayDot(
                          result: log.resultOn(day),
                          size: size,
                          isToday: sameDay(day, log.today),
                        );
                      },
                    ),
                ],
              ),
          ],
        );
      },
    );
  }
}

/// Leyenda de los puntos, dibujada con los propios puntos.
class DotLegend extends StatelessWidget {
  const DotLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final label = Theme.of(context).textTheme.bodySmall;
    Widget item(DayResult r, String text, {bool today = false}) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        DayDot(result: r, size: 10, isToday: today),
        const SizedBox(width: 4),
        Text(text, style: label),
      ],
    );
    return capTextScale(
      Wrap(
        spacing: Space.lg,
        runSpacing: Space.sm,
        children: [
          item(const DayResult(DayStatus.done, 1), 'Cumplido'),
          item(const DayResult(DayStatus.partial, .5), 'Parcial'),
          item(const DayResult(DayStatus.empty), 'Sin registro'),
          item(const DayResult(DayStatus.missed), 'No lo hice'),
          item(const DayResult(DayStatus.over, 1), 'Te pasaste'),
          item(const DayResult(DayStatus.empty), 'Hoy', today: true),
        ],
      ),
    );
  }
}

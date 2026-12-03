import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../core/theme.dart';
import '../../domain/habit_log.dart';
import '../widgets/cell_style.dart';

/// Mapa de calor: una columna por semana, una fila por día.
class Heatmap extends StatelessWidget {
  const Heatmap({super.key, required this.log, this.weeks = 18});
  final HabitLog log;
  final int weeks;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label:
          'Mapa de calor de las últimas $weeks semanas: ${_doneInWindow()} días cumplidos',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: _grid(context)),
            const SizedBox(height: Space.lg),
            const _Legend(),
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
        const gap = 3.0;
        final size = ((box.maxWidth - gap * (weeks - 1)) / weeks).clamp(
          8.0,
          22.0,
        );
        final firstMonday = addDays(startOfWeek(log.today), -7 * (weeks - 1));
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var w = 0; w < weeks; w++)
              Padding(
                padding: EdgeInsets.only(right: w == weeks - 1 ? 0 : gap),
                child: Column(
                  children: [
                    for (var d = 0; d < 7; d++)
                      Container(
                        width: size,
                        height: size,
                        margin: const EdgeInsets.only(bottom: gap),
                        decoration: CellStyle.of(
                          context,
                          log.resultOn(addDays(firstMonday, w * 7 + d)),
                        ).decoration(size * .25),
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget item(BoxDecoration d, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 12, height: 12, decoration: d),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
    BoxDecoration box(Color c) =>
        BoxDecoration(color: c, borderRadius: BorderRadius.circular(3));
    return Wrap(
      spacing: Space.lg,
      runSpacing: Space.sm,
      children: [
        item(box(t.accent), 'Cumplido'),
        item(box(accentTint(context, .35)), 'Parcial'),
        item(box(t.subtle), 'Sin registro'),
        item(box(t.lineStrong), 'No lo hice'),
        item(
          BoxDecoration(
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: t.over, width: 1.5),
          ),
          'Te pasaste',
        ),
      ],
    );
  }
}

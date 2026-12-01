import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../core/theme.dart';
import '../../domain/habit_log.dart';

/// Mapa de calor tipo GitHub: una columna por semana, una fila por día.
class Heatmap extends StatelessWidget {
  const Heatmap({
    super.key,
    required this.log,
    required this.color,
    this.weeks = 18,
  });
  final HabitLog log;
  final Color color;
  final int weeks;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      label:
          'Mapa de calor de las últimas $weeks semanas: ${_doneInWindow()} días cumplidos',
      child: ExcludeSemantics(
        child: Column(
          children: [
            _grid(context, t),
            const SizedBox(height: 12),
            _Legend(color: color),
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

  Widget _grid(BuildContext context, Tokens t) {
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
                      _cell(
                        context,
                        addDays(firstMonday, w * 7 + d),
                        size,
                        gap,
                        t,
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _cell(
    BuildContext context,
    DateTime day,
    double size,
    double gap,
    Tokens t,
  ) {
    final r = log.resultOn(day);
    final bg = switch (r.status) {
      DayStatus.none => null,
      DayStatus.empty => t.subtle,
      DayStatus.over => tint(context, overColor, .9),
      _ =>
        r.progress == 0
            ? t.subtle
            : tint(context, color, .2 + .75 * r.progress),
    };
    return Container(
      width: size,
      height: size,
      margin: EdgeInsets.only(bottom: gap),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(size * .25),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget item(Color c, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: c,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
    return Wrap(
      spacing: 16,
      runSpacing: 6,
      children: [
        item(tint(context, color, .95), 'Cumplido'),
        item(tint(context, color, .4), 'Parcial'),
        item(t.subtle, 'Sin registro'),
        item(tint(context, overColor, .9), 'Te pasaste'),
      ],
    );
  }
}

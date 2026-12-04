import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../core/theme.dart';
import '../../domain/habit_log.dart';
import 'cell_style.dart';

/// Número grande ("17 / 21 días") y debajo una fila con un punto por día.
/// Muestra tantos días como caben (hasta [maxDays]).
class HabitDots extends StatelessWidget {
  const HabitDots({
    super.key,
    required this.log,
    this.maxDays = 21,
    this.size = 8,
  });
  final HabitLog log;
  final int maxDays;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return LayoutBuilder(
      builder: (context, box) {
        final slot = DayDot.slot(size);
        final days = (box.maxWidth / (slot + 1)).floor().clamp(7, maxDays);
        final stats = log.windowStats(days);
        return Semantics(
          label:
              '${stats.done} de ${stats.tracked} días cumplidos en los últimos $days',
          child: ExcludeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${stats.done}',
                        style: const TextStyle(
                          fontFamily: 'InterDisplay',
                          fontSize: 30,
                          height: 1.05,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -1,
                          fontFeatures: tabular,
                        ),
                      ),
                      TextSpan(
                        text: '  / ${stats.tracked} días',
                        style: TextStyle(
                          fontSize: 14,
                          color: t.muted,
                          fontFeatures: tabular,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: Space.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (var i = days - 1; i >= 0; i--)
                      DayDot(
                        result: log.resultOn(addDays(log.today, -i)),
                        size: size,
                        isToday: i == 0,
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

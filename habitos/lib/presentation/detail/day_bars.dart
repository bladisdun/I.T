import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../core/theme.dart';
import '../../domain/habit_log.dart';
import '../../domain/measure_type.dart';
import '../../domain/value_format.dart';

/// Barras de los últimos [days] días, con línea de meta si existe.
class DayBars extends StatelessWidget {
  const DayBars({
    super.key,
    required this.log,
    required this.color,
    this.days = 30,
  });
  final HabitLog log;
  final Color color;
  final int days;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final values = [
      for (var i = days - 1; i >= 0; i--) log.valueOn(addDays(log.today, -i)),
    ];
    final goal =
        log.habit.goalPeriod == GoalPeriod.day &&
            log.habit.type != MeasureType.check
        ? log.habit.goal
        : null;
    final max = [...values, goal ?? 0, 1.0].reduce((a, b) => a > b ? a : b);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 96,
          child: CustomPaint(
            size: Size.infinite,
            painter: _BarsPainter(
              values: values,
              max: max,
              goal: goal,
              color: color,
              grid: t.hairline,
              goalColor: t.muted,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              shortDate(addDays(log.today, -(days - 1))),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (goal != null)
              Text(
                'Meta ${formatValue(log.habit, goal)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            Text('Hoy', style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ],
    );
  }
}

class _BarsPainter extends CustomPainter {
  _BarsPainter({
    required this.values,
    required this.max,
    required this.goal,
    required this.color,
    required this.grid,
    required this.goalColor,
  });
  final List<double> values;
  final double max;
  final double? goal;
  final Color color, grid, goalColor;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawLine(
      Offset(0, size.height),
      Offset(size.width, size.height),
      Paint()..color = grid,
    );
    final slot = size.width / values.length;
    final w = slot * .62;
    for (var i = 0; i < values.length; i++) {
      final v = values[i];
      if (v <= 0) continue;
      final h = (v / max * (size.height - 4)).clamp(3.0, size.height);
      final r = RRect.fromRectAndCorners(
        Rect.fromLTWH(i * slot + (slot - w) / 2, size.height - h, w, h),
        topLeft: const Radius.circular(3),
        topRight: const Radius.circular(3),
      );
      canvas.drawRRect(r, Paint()..color = color);
    }
    if (goal != null) {
      final y = size.height - goal! / max * (size.height - 4);
      final p = Paint()
        ..color = goalColor
        ..strokeWidth = 1;
      for (var x = 0.0; x < size.width; x += 8) {
        canvas.drawLine(Offset(x, y), Offset(x + 4, y), p);
      }
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) =>
      old.values != values ||
      old.max != max ||
      old.goal != goal ||
      old.color != color;
}

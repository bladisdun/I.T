import 'habit.dart';
import 'measure_type.dart';

String _num(double v) {
  final s = v == v.roundToDouble()
      ? v.toInt().toString()
      : v.toStringAsFixed(1);
  return s.replaceAll('.', ',');
}

String formatMinutes(double minutes) {
  final m = minutes.round();
  if (m < 60) return '$m min';
  final h = m ~/ 60, r = m % 60;
  return r == 0 ? '$h h' : '$h h $r min';
}

String formatClockMinutes(double minutes) {
  final m = minutes.round();
  return '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';
}

String formatDuration(Duration d) {
  if (d.inDays > 0) return '${d.inDays} d ${d.inHours % 24} h';
  if (d.inHours > 0) return '${d.inHours} h ${d.inMinutes % 60} min';
  return '${d.inMinutes} min';
}

String formatStopwatch(Duration d) {
  String two(int n) => n.toString().padLeft(2, '0');
  final h = d.inHours;
  return '${h > 0 ? '$h:' : ''}${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
}

/// Texto de un valor según el tipo de hábito.
String formatValue(Habit h, double v) => switch (h.type) {
  MeasureType.check => v > 0 ? 'Hecho' : 'Pendiente',
  MeasureType.count => '${_num(v)} ${h.unit.isEmpty ? 'veces' : h.unit}',
  MeasureType.quantity => '${_num(v)} ${h.unit}'.trim(),
  MeasureType.duration => formatMinutes(v),
  MeasureType.rating => '${_num(v)}/5',
  MeasureType.timeOfDay => formatClockMinutes(v),
  MeasureType.abstain => formatDuration(Duration(minutes: v.round())),
};

/// Versión corta para celdas pequeñas (tabla y calendario).
String formatCell(Habit h, double v) => switch (h.type) {
  MeasureType.check => '✓',
  MeasureType.duration => v >= 60 ? '${_num(v / 60)}h' : _num(v),
  MeasureType.timeOfDay => formatClockMinutes(v),
  MeasureType.abstain => '✕',
  _ => _num(v),
};

String goalLabel(Habit h) {
  final g = h.goal;
  if (g == null) return 'Sin meta';
  if (h.type == MeasureType.abstain) return 'Meta: ${_num(g)} días';
  final prefix = h.goalMode == GoalMode.atMost ? 'máx.' : 'mín.';
  final period = switch (h.goalPeriod) {
    GoalPeriod.day => 'al día',
    GoalPeriod.week => 'a la semana',
    GoalPeriod.month => 'al mes',
  };
  final what = h.type == MeasureType.check
      ? '${_num(g)} ${g == 1 ? 'vez' : 'veces'}'
      : formatValue(h, g);
  return 'Meta: $prefix $what $period';
}

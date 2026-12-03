import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/habit_log.dart';

/// Aspecto de una celda de día (tabla, calendario y mapa de calor).
/// Un solo lugar define cómo se ve cada estado, para que las tres vistas coincidan.
class CellStyle {
  const CellStyle({this.fill, this.border, required this.ink});

  /// null = sin relleno.
  final Color? fill;

  /// Contorno; se usa para "te pasaste" (forma distinta, no solo color).
  final Color? border;

  /// Color del texto dentro de la celda.
  final Color ink;

  static CellStyle of(BuildContext context, DayResult r) {
    final t = context.tokens;
    switch (r.status) {
      case DayStatus.none:
        return CellStyle(ink: t.muted);
      case DayStatus.empty:
        return CellStyle(fill: t.subtle, ink: t.muted);
      case DayStatus.missed:
        // Gris más marcado que "sin registro"; en tabla y calendario lleva además una ×.
        return CellStyle(fill: t.lineStrong, ink: t.ink);
      case DayStatus.over:
        return CellStyle(border: t.over, ink: t.over);
      case DayStatus.partial:
        return CellStyle(
          fill: accentTint(context, .14 + .42 * r.progress),
          ink: t.ink,
        );
      case DayStatus.done:
        if (r.progress == 0) return CellStyle(fill: t.subtle, ink: t.muted);
        return CellStyle(fill: t.accent, ink: readableOn(t.accent));
    }
  }

  BoxDecoration decoration(double radius) => BoxDecoration(
    color: fill,
    borderRadius: BorderRadius.circular(radius),
    border: border == null ? null : Border.all(color: border!, width: 1.5),
  );
}

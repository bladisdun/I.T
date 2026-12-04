import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/habit_log.dart';

/// Aspecto de un día como punto (tarjetas, tabla, calendario y detalle).
/// Un solo lugar define cómo se ve cada estado, para que todas las vistas coincidan:
///
/// * hecho: punto de tinta; parcial: punto gris más o menos oscuro
/// * sin registro: punto gris claro; no lo hice: anillo hueco
/// * te pasaste: anillo rojo; fuera de rango: punto diminuto
class CellStyle {
  const CellStyle({this.fill, this.border, required this.ink});

  /// null = sin relleno.
  final Color? fill;

  /// Contorno de los estados "no lo hice" y "te pasaste" (forma distinta, no solo color).
  final Color? border;

  /// Color del texto dentro del punto.
  final Color ink;

  static CellStyle of(BuildContext context, DayResult r) {
    final t = context.tokens;
    switch (r.status) {
      case DayStatus.none:
        return CellStyle(ink: t.muted);
      case DayStatus.empty:
        return CellStyle(fill: t.dotEmpty, ink: t.muted);
      case DayStatus.missed:
        return CellStyle(border: t.lineStrong, ink: t.muted);
      case DayStatus.over:
        return CellStyle(border: t.over, ink: t.over);
      case DayStatus.partial:
        final fill = accentTint(context, .22 + .5 * r.progress);
        return CellStyle(fill: fill, ink: readableOn(fill));
      case DayStatus.done:
        // Un límite sin superar y sin registro cuenta como cumplido, pero se ve apagado.
        if (r.progress == 0) return CellStyle(fill: t.dotEmpty, ink: t.muted);
        return CellStyle(fill: t.ink, ink: t.onInk);
    }
  }

  BoxDecoration decoration() => BoxDecoration(
    shape: BoxShape.circle,
    color: fill,
    border: border == null ? null : Border.all(color: border!, width: 1.5),
  );
}

/// Un día como punto. El espacio que ocupa es siempre el mismo, con o sin
/// anillo de "hoy", para que no se desalineen las filas.
class DayDot extends StatelessWidget {
  const DayDot({
    super.key,
    required this.result,
    this.size = 10,
    this.isToday = false,
    this.child,
  });

  final DayResult result;
  final double size;
  final bool isToday;

  /// Contenido centrado (el número del día o el valor).
  final Widget? child;

  /// Espacio que ocupa el anillo de "hoy" alrededor del punto.
  static double slot(double size) => size + 6;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final slotSize = slot(size);
    final Widget dot;
    if (result.status == DayStatus.none) {
      // Futuro o anterior al inicio: un punto diminuto, solo para marcar el ritmo.
      dot = Container(
        width: size * .32,
        height: size * .32,
        decoration: BoxDecoration(color: t.lineStrong, shape: BoxShape.circle),
      );
    } else {
      dot = Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: CellStyle.of(context, result).decoration(),
        child: child,
      );
    }
    return Container(
      width: slotSize,
      height: slotSize,
      alignment: Alignment.center,
      decoration: isToday
          ? BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: t.today, width: 1.5),
            )
          : null,
      child: dot,
    );
  }
}

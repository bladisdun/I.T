import 'dart:async';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../core/habit_icons.dart';
import '../../core/theme.dart';

/// Encabezado grande de pantalla.
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
  });
  final String title;
  final String? subtitle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Space.page,
        Space.xl,
        Space.sm,
        Space.sm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(title, style: text.titleLarge),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: Space.xs),
                  Text(subtitle!, style: text.bodySmall),
                ],
              ],
            ),
          ),
          ...actions,
        ],
      ),
    );
  }
}

/// Identidad de un hábito: su icono Lucide en una ficha gris redondeada.
class HabitIcon extends StatelessWidget {
  const HabitIcon(
    this.iconKey, {
    super.key,
    this.size = 40,
    this.onCanvas = false,
  });
  final String iconKey;
  final double size;

  /// Sobre el lienzo gris (no sobre una tarjeta): la ficha es blanca para distinguirse.
  final bool onCanvas;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: onCanvas ? t.card : t.subtle,
        borderRadius: BorderRadius.circular(size * .32),
      ),
      child: Icon(habitIconData(iconKey), size: size * .5, color: t.ink),
    );
  }
}

class MonthHeader extends StatelessWidget {
  const MonthHeader({super.key, required this.month, required this.onChanged});
  final DateTime month;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SizedBox(width: Space.page),
        Expanded(
          child: Text(
            monthTitle(month),
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontSize: 16),
          ),
        ),
        IconButton(
          tooltip: 'Mes anterior',
          icon: const Icon(LucideIcons.chevronLeft, size: 20),
          onPressed: () => onChanged(addMonths(month, -1)),
        ),
        IconButton(
          tooltip: 'Mes siguiente',
          icon: const Icon(LucideIcons.chevronRight, size: 20),
          onPressed: () => onChanged(addMonths(month, 1)),
        ),
        const SizedBox(width: Space.sm),
      ],
    );
  }
}

/// Reconstruye cada segundo (cronómetro y contador de abstinencia).
class Ticking extends StatefulWidget {
  const Ticking({super.key, required this.builder});
  final Widget Function(BuildContext context, DateTime now) builder;

  @override
  State<Ticking> createState() => _TickingState();
}

class _TickingState extends State<Ticking> {
  late final Timer _timer = Timer.periodic(
    const Duration(seconds: 1),
    (_) => setState(() {}),
  );

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, DateTime.now());
}

Future<bool> confirm(
  BuildContext context, {
  required String title,
  String? body,
  required String action,
  bool destructive = false,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 17),
      ),
      content: body == null
          ? null
          : Text(
              body,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(fontSize: 14),
            ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          style: destructive
              ? TextButton.styleFrom(foregroundColor: context.tokens.over)
              : null,
          child: Text(action),
        ),
      ],
    ),
  );
  return ok ?? false;
}

void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

/// Las cuadrículas de celdas fijas (tabla, calendario, selector de día) limitan
/// el escalado de texto; el resto de la app escala completo.
Widget capTextScale(Widget child, {double max = 1.3}) =>
    MediaQuery.withClampedTextScaling(maxScaleFactor: max, child: child);

/// Limita el ancho del contenido en tabletas y teléfonos en horizontal.
class ContentWidth extends StatelessWidget {
  const ContentWidth({super.key, required this.child, this.maxWidth = 720});
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import 'pressable.dart';

/// Una pestaña de la navegación principal.
typedef NavDestination = ({IconData icon, String label});

const mainDestinations = <NavDestination>[
  (icon: LucideIcons.circleCheck, label: 'Hoy'),
  (icon: LucideIcons.layoutGrid, label: 'Tabla'),
  (icon: LucideIcons.calendarDays, label: 'Calendario'),
];

/// Altura que deben reservar las pantallas al final para que la barra flotante
/// no tape su contenido.
const floatingNavInset = 104.0;

/// Barra inferior flotante: la pestaña activa es una píldora con icono y nombre,
/// las demás solo icono. El botón "+" va aparte.
class FloatingNav extends StatelessWidget {
  const FloatingNav({
    super.key,
    required this.index,
    required this.onSelect,
    required this.onAdd,
  });

  final int index;
  final ValueChanged<int> onSelect;
  final VoidCallback onAdd;

  static const _height = 64.0;
  static const _pad = 6.0;
  static const _iconSlot = 52.0;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.md),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: _height,
              padding: const EdgeInsets.all(_pad),
              decoration: BoxDecoration(
                color: t.ink,
                borderRadius: Radii.controlAll,
              ),
              child: LayoutBuilder(
                builder: (context, box) {
                  final n = mainDestinations.length;
                  final selectedWidth = box.maxWidth - _iconSlot * (n - 1);
                  return Row(
                    children: [
                      for (var i = 0; i < n; i++)
                        _Item(
                          destination: mainDestinations[i],
                          selected: i == index,
                          width: i == index ? selectedWidth : _iconSlot,
                          onTap: () => onSelect(i),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(width: Space.sm),
          Pressable(
            label: 'Nuevo hábito',
            minSize: _height,
            haptic: true,
            onTap: onAdd,
            child: Container(
              width: _height,
              height: _height,
              decoration: BoxDecoration(color: t.ink, shape: BoxShape.circle),
              child: Icon(LucideIcons.plus, size: 26, color: t.onInk),
            ),
          ),
        ],
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.destination,
    required this.selected,
    required this.width,
    required this.onTap,
  });
  final NavDestination destination;
  final bool selected;
  final double width;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Pressable(
      label: destination.label,
      selected: selected,
      minSize: 52,
      expand: true,
      onTap: onTap,
      child: AnimatedContainer(
        duration: motion(context, 220),
        curve: easeOut,
        width: width,
        height: FloatingNav._height - FloatingNav._pad * 2,
        decoration: BoxDecoration(
          color: selected ? t.onInk : Colors.transparent,
          borderRadius: Radii.controlAll,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              destination.icon,
              size: 22,
              color: selected ? t.ink : t.onInk.withValues(alpha: .72),
            ),
            if (selected) ...[
              const SizedBox(width: Space.sm),
              Flexible(
                child: Text(
                  destination.label,
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: t.ink,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

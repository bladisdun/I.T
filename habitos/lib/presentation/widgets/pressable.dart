import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';

/// Base de todo control tocable propio: zona táctil mínima de 48 dp,
/// feedback inmediato al presionar (escala sutil, sin mover el layout),
/// háptico opcional y semántica de botón.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    required this.onTap,
    this.label,
    this.minSize = 48,
    this.pressedScale = .96,
    this.haptic = false,
    this.selected,
    this.checked,
    this.expand = false,
  });

  final Widget child;
  final VoidCallback? onTap;

  /// Nombre para lectores de pantalla. Si se da, sustituye al texto del hijo.
  final String? label;
  final double minSize;
  final double pressedScale;
  final bool haptic;
  final bool? selected;
  final bool? checked;

  /// Para celdas de cuadrícula: el hijo ocupa todo el espacio que le dan.
  /// Si es false, el control mide lo que su hijo (con mínimo [minSize]).
  final bool expand;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v && mounted) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final scaled = AnimatedScale(
      scale: _down ? widget.pressedScale : 1,
      duration: motion(context, _down ? 90 : 160),
      curve: easeOut,
      child: widget.child,
    );
    return Semantics(
      button: true,
      enabled: enabled,
      selected: widget.selected,
      checked: widget.checked,
      label: widget.label,
      excludeSemantics: widget.label != null,
      onTap: widget.onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => _set(true) : null,
        onTapUp: enabled ? (_) => _set(false) : null,
        onTapCancel: () => _set(false),
        onTap: enabled
            ? () {
                if (widget.haptic) HapticFeedback.selectionClick();
                widget.onTap!();
              }
            : null,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: widget.minSize,
            minHeight: widget.minSize,
          ),
          child: widget.expand
              ? scaled
              : Center(widthFactor: 1, heightFactor: 1, child: scaled),
        ),
      ),
    );
  }
}

import 'package:flutter/widgets.dart';

import 'habit_controller.dart';

/// Expone el [HabitController] al árbol de widgets y reconstruye al cambiar.
class HabitScope extends InheritedNotifier<HabitController> {
  const HabitScope({
    super.key,
    required HabitController controller,
    required super.child,
  }) : super(notifier: controller);

  static HabitController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HabitScope>()!.notifier!;

  /// Para acciones (botones) que no necesitan reconstruirse.
  static HabitController read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<HabitScope>()!.notifier!;
}

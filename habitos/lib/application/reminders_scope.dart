import 'package:flutter/widgets.dart';

import 'reminder_scheduler.dart';

/// Expone el [ReminderScheduler] (y con él el servicio de notificaciones).
class RemindersScope extends InheritedWidget {
  const RemindersScope({
    super.key,
    required this.scheduler,
    required super.child,
  });
  final ReminderScheduler scheduler;

  static ReminderScheduler of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<RemindersScope>()!.scheduler;

  @override
  bool updateShouldNotify(RemindersScope old) => scheduler != old.scheduler;
}

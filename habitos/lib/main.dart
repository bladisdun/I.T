import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'application/app_deps.dart';
import 'application/habit_controller.dart';
import 'application/notification_service.dart';
import 'application/reminder_scheduler.dart';
import 'data/memory_habit_repository.dart';
import 'data/sqlite_habit_repository.dart';
import 'dev/demo_data.dart';
import 'dev/preview_notification_service.dart';
import 'platform/local_notification_service.dart';
import 'presentation/startup.dart';

/// SQLite y notificaciones locales en el teléfono. En web (solo vista previa) se
/// usa memoria y no hay notificaciones; con `--dart-define=DEMO=false` arranca
/// vacía, sin datos de ejemplo.
Future<AppDeps> _open() async {
  final controller = kIsWeb
      ? HabitController(MemoryHabitRepository())
      : HabitController(await SqliteHabitRepository.open());
  await controller.load();
  if (kIsWeb && const bool.fromEnvironment('DEMO', defaultValue: true)) {
    await seedDemoData(controller);
  }

  NotificationService notifications = kIsWeb
      ? PreviewNotificationService()
      : LocalNotificationService();
  try {
    await notifications.init();
  } catch (e) {
    // Sin notificaciones la app funciona igual.
    debugPrint('No se pudieron iniciar las notificaciones: $e');
    notifications = NoopNotificationService();
  }
  final scheduler = ReminderScheduler(controller, notifications)..start();
  return AppDeps(controller: controller, scheduler: scheduler);
}

void main() => runApp(const Startup(open: _open));

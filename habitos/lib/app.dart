import 'package:material_ui/material_ui.dart';

import 'application/habit_controller.dart';
import 'application/habit_scope.dart';
import 'application/notification_service.dart';
import 'application/reminder_scheduler.dart';
import 'application/reminders_scope.dart';
import 'core/theme.dart';
import 'presentation/home_shell.dart';

class HabitosApp extends StatelessWidget {
  const HabitosApp({super.key, required this.controller, this.scheduler});
  final HabitController controller;

  /// Programador de recordatorios; sin él (pruebas) no hay notificaciones.
  final ReminderScheduler? scheduler;

  @override
  Widget build(BuildContext context) {
    return HabitScope(
      controller: controller,
      child: RemindersScope(
        scheduler:
            scheduler ??
            ReminderScheduler(
              controller,
              NoopNotificationService(),
              observeLifecycle: false,
            ),
        child: MaterialApp(
          title: 'Hábitos',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          themeMode: ThemeMode.system,
          home: const HomeShell(),
        ),
      ),
    );
  }
}

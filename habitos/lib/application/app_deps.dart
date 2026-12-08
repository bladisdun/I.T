import 'habit_controller.dart';
import 'reminder_scheduler.dart';

/// Lo que la app necesita para arrancar.
class AppDeps {
  const AppDeps({required this.controller, required this.scheduler});
  final HabitController controller;
  final ReminderScheduler scheduler;
}

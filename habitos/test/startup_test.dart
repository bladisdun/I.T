import 'package:flutter_test/flutter_test.dart';
import 'package:habitos/application/app_deps.dart';
import 'package:habitos/application/habit_controller.dart';
import 'package:habitos/application/notification_service.dart';
import 'package:habitos/application/reminder_scheduler.dart';
import 'package:habitos/data/memory_habit_repository.dart';
import 'package:habitos/presentation/startup.dart';

void main() {
  testWidgets('carga: muestra progreso y luego la app', (t) async {
    await t.pumpWidget(
      Startup(
        open: () async {
          final c = HabitController(MemoryHabitRepository());
          await c.load();
          return AppDeps(
            controller: c,
            scheduler: ReminderScheduler(
              c,
              NoopNotificationService(),
              observeLifecycle: false,
            ),
          );
        },
      ),
    );
    expect(find.bySemanticsLabel('Cargando tus hábitos'), findsOneWidget);
    await t.pumpAndSettle();
    expect(find.text('Aún no tienes hábitos'), findsOneWidget);
  });

  testWidgets('error: explica qué pasó y permite reintentar', (t) async {
    var attempts = 0;
    await t.pumpWidget(
      Startup(
        open: () async {
          if (++attempts == 1) throw Exception('disco lleno');
          final c = HabitController(MemoryHabitRepository());
          await c.load();
          return AppDeps(
            controller: c,
            scheduler: ReminderScheduler(
              c,
              NoopNotificationService(),
              observeLifecycle: false,
            ),
          );
        },
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('No se pudieron abrir tus hábitos'), findsOneWidget);
    await t.tap(find.text('Reintentar'));
    await t.pumpAndSettle();
    expect(find.text('Aún no tienes hábitos'), findsOneWidget);
    expect(attempts, 2);
  });
}

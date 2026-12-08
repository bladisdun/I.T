import '../application/habit_controller.dart';
import '../core/dates.dart';
import '../domain/habit.dart';
import '../domain/measure_type.dart';

/// Datos de ejemplo para la vista previa web. No se usan en el teléfono.
Future<void> seedDemoData(HabitController c) async {
  if (!c.isEmpty) return;
  final today = c.today;
  final start = addDays(today, -60);
  Future<Habit> make(Habit h) async {
    await c.saveHabit(h);
    return c.habits.firstWhere((x) => x.name == h.name);
  }

  final read = await make(
    Habit(
      name: 'Leer',
      reminderMinutes: 20 * 60,
      icon: 'book-open',
      type: MeasureType.duration,
      goal: 30,
      startDate: start,
    ),
  );
  final water = await make(
    Habit(
      name: 'Beber agua',
      icon: 'droplet',
      type: MeasureType.count,
      unit: 'vasos',
      goal: 8,
      startDate: start,
    ),
  );
  final run = await make(
    Habit(
      name: 'Correr',
      icon: 'footprints',
      type: MeasureType.quantity,
      unit: 'km',
      goal: 3,
      goalPeriod: GoalPeriod.week,
      startDate: start,
    ),
  );
  final med = await make(
    Habit(
      name: 'Meditar',
      reminderMinutes: 7 * 60 + 30,
      icon: 'brain',
      type: MeasureType.check,
      startDate: start,
    ),
  );
  final wake = await make(
    Habit(
      name: 'Despertar temprano',
      icon: 'sun',
      type: MeasureType.timeOfDay,
      goal: 390,
      goalMode: GoalMode.atMost,
      startDate: start,
    ),
  );
  final mood = await make(
    Habit(
      name: 'Ánimo',
      icon: 'smile',
      type: MeasureType.rating,
      startDate: start,
    ),
  );
  final social = await make(
    Habit(
      name: 'Redes sociales',
      icon: 'smartphone',
      type: MeasureType.duration,
      goal: 45,
      goalMode: GoalMode.atMost,
      startDate: start,
    ),
  );
  await make(
    Habit(
      name: 'Sin azúcar',
      icon: 'candy',
      type: MeasureType.abstain,
      goal: 30,
      startDate: addDays(today, -12),
    ),
  );

  for (var i = 60; i >= 0; i--) {
    final d = addDays(today, -i);
    if (i % 7 != 3) await c.add(read, d, 15 + (i * 7) % 40.0);
    await c.add(water, d, (3 + (i * 5) % 7).toDouble());
    if (i == 0) {
      await c.markMissed(run, d);
    } else if (i % 3 == 0) {
      await c.add(run, d, 2 + (i % 4).toDouble());
    }
    if (i % 4 != 1) {
      await c.toggleCheck(med, d);
    } else if (i % 8 == 1) {
      await c.markMissed(med, d);
    }
    if (i % 5 != 2) await c.setSingle(wake, d, 360 + (i * 11) % 70.0);
    if (i % 6 != 0) await c.setSingle(mood, d, 2 + (i * 3) % 4.0);
    await c.add(social, d, 20 + (i * 13) % 50.0);
  }
}

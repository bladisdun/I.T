import 'habit.dart';
import 'habit_log.dart';
import 'reminder_settings.dart';

/// Un aviso que la plataforma debe programar.
class PlannedReminder {
  const PlannedReminder({
    required this.id,
    required this.title,
    required this.body,
    required this.at,
    this.repeatsDaily = false,
  });

  final int id;
  final String title;
  final String body;

  /// Primera vez que debe sonar (hora local del dispositivo).
  final DateTime at;

  /// Si se repite cada día a la misma hora a partir de [at].
  final bool repeatsDaily;

  @override
  String toString() =>
      'PlannedReminder($id, $title, $at${repeatsDaily ? ', diario' : ''})';
}

/// Decide qué avisos programar. Es una función pura: recibe el estado y la hora
/// actual y devuelve la agenda, así se puede probar sin plataforma.
///
/// Para cada recordatorio (de un hábito o el repaso del día) se programa:
///  * un aviso suelto para **hoy**, solo si la hora aún no pasó y sigue pendiente;
///  * un aviso **diario** que empieza mañana.
/// La agenda se recalcula cada vez que cambian los datos, por eso si ya cumpliste
/// el hábito antes de la hora, el aviso de hoy desaparece.
abstract final class ReminderPlanner {
  /// Identificadores estables: así reprogramar sustituye en vez de duplicar.
  static const _slots = 4;
  static int todayIdFor(Habit h) => h.id! * _slots;
  static int dailyIdFor(Habit h) => h.id! * _slots + 1;
  static const reviewTodayId = 1;
  static const reviewDailyId = 2;
  static const testId = 3;

  static List<PlannedReminder> plan({
    required List<Habit> habits,
    required HabitLog Function(Habit) logOf,
    required ReminderSettings settings,
    required DateTime now,
  }) {
    final today = DateTime(now.year, now.month, now.day);
    DateTime at(DateTime day, int minutes) =>
        DateTime(day.year, day.month, day.day, minutes ~/ 60, minutes % 60);
    final tomorrow = DateTime(today.year, today.month, today.day + 1);

    bool pending(Habit h) {
      final log = logOf(h);
      if (!log.isTracked(today)) return false;
      return !log.resultOn(today).done && !log.missedOn(today);
    }

    final out = <PlannedReminder>[];

    for (final h in habits) {
      final m = h.reminderMinutes;
      if (m == null || h.id == null) continue;
      const body = 'Es hora de cumplirlo. Regístralo en la app.';
      final todayAt = at(today, m);
      if (todayAt.isAfter(now) && pending(h)) {
        out.add(
          PlannedReminder(
            id: todayIdFor(h),
            title: h.name,
            body: body,
            at: todayAt,
          ),
        );
      }
      out.add(
        PlannedReminder(
          id: dailyIdFor(h),
          title: h.name,
          body: body,
          at: at(tomorrow, m),
          repeatsDaily: true,
        ),
      );
    }

    if (settings.reviewEnabled) {
      final todayAt = at(today, settings.reviewMinutes);
      final left = habits.where(pending).length;
      if (todayAt.isAfter(now) && left > 0) {
        out.add(
          PlannedReminder(
            id: reviewTodayId,
            title: 'Repaso del día',
            body: left == 1
                ? 'Te falta 1 hábito por registrar hoy.'
                : 'Te faltan $left hábitos por registrar hoy.',
            at: todayAt,
          ),
        );
      }
      out.add(
        PlannedReminder(
          id: reviewDailyId,
          title: 'Repaso del día',
          body: 'Repasa tus hábitos de hoy y registra lo que hiciste.',
          at: at(tomorrow, settings.reviewMinutes),
          repeatsDaily: true,
        ),
      );
    }
    return out;
  }
}

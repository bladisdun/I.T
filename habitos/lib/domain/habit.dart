import 'measure_type.dart';

const defaultHabitIcon = 'circle-dot';

class Habit {
  const Habit({
    this.id,
    required this.name,
    this.icon = defaultHabitIcon,
    this.type = MeasureType.check,
    this.unit = '',
    this.goal,
    this.goalMode = GoalMode.atLeast,
    this.goalPeriod = GoalPeriod.day,
    required this.startDate,
    this.timerStart,
    this.sortOrder = 0,
    this.reminderMinutes,
  });

  final int? id;
  final String name;

  /// Clave del icono Lucide (ver `core/habit_icons.dart`).
  final String icon;
  final MeasureType type;
  final String unit;
  final double? goal;
  final GoalMode goalMode;
  final GoalPeriod goalPeriod;

  /// Desde cuándo cuenta el hábito. Para "tiempo sin hacerlo" incluye la hora.
  final DateTime startDate;

  /// Si hay un cronómetro corriendo, cuándo empezó.
  final DateTime? timerStart;
  final int sortOrder;

  /// Hora del recordatorio diario, en minutos desde medianoche. null = sin recordatorio.
  final int? reminderMinutes;

  Habit copyWith({
    int? id,
    String? name,
    String? icon,
    String? unit,
    double? goal,
    bool clearGoal = false,
    GoalMode? goalMode,
    GoalPeriod? goalPeriod,
    DateTime? startDate,
    DateTime? timerStart,
    bool clearTimer = false,
    int? sortOrder,
    int? reminderMinutes,
    bool clearReminder = false,
  }) => Habit(
    id: id ?? this.id,
    name: name ?? this.name,
    icon: icon ?? this.icon,
    type: type,
    unit: unit ?? this.unit,
    goal: clearGoal ? null : (goal ?? this.goal),
    goalMode: goalMode ?? this.goalMode,
    goalPeriod: goalPeriod ?? this.goalPeriod,
    startDate: startDate ?? this.startDate,
    timerStart: clearTimer ? null : (timerStart ?? this.timerStart),
    sortOrder: sortOrder ?? this.sortOrder,
    reminderMinutes: clearReminder
        ? null
        : (reminderMinutes ?? this.reminderMinutes),
  );
}

/// Un registro. Su significado depende del tipo del hábito:
/// sí/no → 1, veces/cantidad/tiempo → cantidad, valoración → nota,
/// hora → minutos desde medianoche, sin hacerlo → una recaída (1).
class Entry {
  const Entry({
    this.id,
    required this.habitId,
    required this.at,
    required this.value,
    this.note = '',
    this.missed = false,
  });

  final int? id;
  final int habitId;
  final DateTime at;
  final double value;
  final String note;

  /// Marca explícita de "no lo hice" ese día (no lleva valor).
  final bool missed;

  Entry copyWith({int? id}) => Entry(
    id: id ?? this.id,
    habitId: habitId,
    at: at,
    value: value,
    note: note,
    missed: missed,
  );
}

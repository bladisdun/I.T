import '../domain/habit.dart';
import '../domain/measure_type.dart';

extension HabitMap on Habit {
  Map<String, Object?> toMap() => {
    'id': id,
    'name': name,
    // La columna se llama `emoji` por herencia; ahora guarda la clave del icono.
    'emoji': icon,
    // Columna heredada: ya no hay color por hábito.
    'color_index': 0,
    'type': type.name,
    'unit': unit,
    'goal': goal,
    'goal_mode': goalMode.name,
    'goal_period': goalPeriod.name,
    'start_date': startDate.millisecondsSinceEpoch,
    'timer_start': timerStart?.millisecondsSinceEpoch,
    'sort_order': sortOrder,
    'reminder': reminderMinutes,
  };

  static Habit fromMap(Map<String, Object?> m) => Habit(
    id: m['id'] as int?,
    name: m['name'] as String,
    icon: m['emoji'] as String,
    type: MeasureType.values.byName(m['type'] as String),
    unit: m['unit'] as String,
    goal: (m['goal'] as num?)?.toDouble(),
    goalMode: GoalMode.values.byName(m['goal_mode'] as String),
    goalPeriod: GoalPeriod.values.byName(m['goal_period'] as String),
    startDate: DateTime.fromMillisecondsSinceEpoch(m['start_date'] as int),
    timerStart: m['timer_start'] == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(m['timer_start'] as int),
    sortOrder: m['sort_order'] as int,
    // Las copias y bases anteriores no tienen recordatorio.
    reminderMinutes: (m['reminder'] as num?)?.toInt(),
  );
}

extension EntryMap on Entry {
  Map<String, Object?> toMap() => {
    'id': id,
    'habit_id': habitId,
    'at': at.millisecondsSinceEpoch,
    'value': value,
    'note': note,
    'missed': missed ? 1 : 0,
  };

  static Entry fromMap(Map<String, Object?> m) => Entry(
    id: m['id'] as int?,
    habitId: m['habit_id'] as int,
    at: DateTime.fromMillisecondsSinceEpoch(m['at'] as int),
    value: (m['value'] as num).toDouble(),
    note: m['note'] as String,
    // Las copias y bases anteriores no tienen la columna: cuenta como falso.
    missed: ((m['missed'] as num?) ?? 0) == 1,
  );
}

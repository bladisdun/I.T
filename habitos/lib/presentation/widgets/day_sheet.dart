import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/habit_scope.dart';
import '../../core/dates.dart';
import '../../core/theme.dart';
import '../../domain/habit.dart';
import '../../domain/measure_type.dart';
import '../../domain/value_format.dart';
import 'habit_tile.dart';

/// Hoja inferior para ver y editar los registros de uno o varios hábitos en un día.
void showDaySheet(BuildContext context, DateTime day, List<Habit> habits) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => HabitScope(
      controller: HabitScope.read(context),
      child: _DaySheet(day: day, habits: habits),
    ),
  );
}

class _DaySheet extends StatelessWidget {
  const _DaySheet({required this.day, required this.habits});
  final DateTime day;
  final List<Habit> habits;

  @override
  Widget build(BuildContext context) {
    final c = HabitScope.of(context);
    final visible = [
      for (final h in habits)
        if (!dateOnly(h.startDate).isAfter(day)) c.habitById(h.id!) ?? h,
    ];
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .8,
      ),
      child: ListView(
        shrinkWrap: true,
        padding: EdgeInsets.only(
          bottom: 20 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(
              longDate(day),
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontSize: 17),
            ),
          ),
          if (visible.isEmpty)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Ningún hábito estaba activo este día.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          for (final h in visible) ...[
            HabitTile(habit: h, day: day),
            _Entries(habit: h, day: day),
          ],
        ],
      ),
    );
  }
}

class _Entries extends StatelessWidget {
  const _Entries({required this.habit, required this.day});
  final Habit habit;
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final c = HabitScope.of(context);
    final entries = c.logOf(habit).entriesOn(day);
    if (entries.isEmpty || habit.type == MeasureType.check) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(left: 72, right: 12),
      child: Column(
        children: [
          for (final e in entries)
            Row(
              children: [
                Text(clock(e.at), style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    habit.type == MeasureType.abstain
                        ? 'Recaída'
                        : formatValue(habit, e.value),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                IconButton(
                  tooltip: 'Eliminar registro',
                  iconSize: 18,
                  color: context.tokens.muted,
                  icon: const Icon(LucideIcons.x),
                  onPressed: () => c.removeEntry(e),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

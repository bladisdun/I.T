import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/habit_scope.dart';
import '../../core/dates.dart';
import '../../core/habit_icons.dart';
import '../../core/theme.dart';
import '../../domain/habit.dart';
import '../../domain/measure_type.dart';
import '../../domain/value_format.dart';
import '../widgets/common.dart';
import '../widgets/notification_permission.dart';
import '../widgets/pressable.dart';

void openHabitForm(BuildContext context, {Habit? habit}) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => HabitFormScreen(habit: habit),
    ),
  );
}

class HabitFormScreen extends StatefulWidget {
  const HabitFormScreen({super.key, this.habit});
  final Habit? habit;

  @override
  State<HabitFormScreen> createState() => _HabitFormScreenState();
}

class _HabitFormScreenState extends State<HabitFormScreen> {
  late final _name = TextEditingController(text: widget.habit?.name ?? '');
  late final _unit = TextEditingController(text: widget.habit?.unit ?? '');
  late final _goal = TextEditingController(text: _initialGoalText());

  late String _icon = widget.habit?.icon ?? defaultHabitIcon;
  late MeasureType _type = widget.habit?.type ?? MeasureType.check;
  late bool _hasGoal = widget.habit?.goal != null;
  late GoalMode _mode = widget.habit?.goalMode ?? GoalMode.atLeast;
  late GoalPeriod _period = widget.habit?.goalPeriod ?? GoalPeriod.day;
  late DateTime _start = widget.habit?.startDate ?? DateTime.now();
  TimeOfDay _goalTime = const TimeOfDay(hour: 7, minute: 0);
  late bool _remind = widget.habit?.reminderMinutes != null;
  TimeOfDay _remindTime = const TimeOfDay(hour: 20, minute: 0);

  bool get _editing => widget.habit != null;

  String _initialGoalText() {
    final g = widget.habit?.goal;
    if (g == null) return '';
    if (widget.habit!.type == MeasureType.timeOfDay) return '';
    return g == g.roundToDouble() ? g.toInt().toString() : g.toString();
  }

  @override
  void initState() {
    super.initState();
    final g = widget.habit?.goal;
    if (g != null && widget.habit!.type == MeasureType.timeOfDay) {
      _goalTime = TimeOfDay(hour: g ~/ 60, minute: (g % 60).toInt());
    }
    final r = widget.habit?.reminderMinutes;
    if (r != null) _remindTime = TimeOfDay(hour: r ~/ 60, minute: r % 60);
    _normalize();
  }

  /// Ajusta modo y periodo a lo que tiene sentido para el tipo elegido.
  void _normalize() {
    switch (_type) {
      case MeasureType.check:
        if (_period == GoalPeriod.day) _period = GoalPeriod.week;
        _mode = GoalMode.atLeast;
      case MeasureType.abstain:
        _period = GoalPeriod.day;
        _mode = GoalMode.atLeast;
      case MeasureType.rating:
        _period = GoalPeriod.day;
        _mode = GoalMode.atLeast;
      case MeasureType.timeOfDay:
        _period = GoalPeriod.day;
      default:
        break;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _unit.dispose();
    _goal.dispose();
    super.dispose();
  }

  double? get _goalValue {
    if (!_hasGoal) return null;
    if (_type == MeasureType.timeOfDay) {
      return (_goalTime.hour * 60 + _goalTime.minute).toDouble();
    }
    return double.tryParse(_goal.text.trim().replaceAll(',', '.'));
  }

  /// Mensaje de ayuda o error de la meta; null si es válida.
  String? get _goalError {
    if (!_hasGoal || _type == MeasureType.timeOfDay) return null;
    final text = _goal.text.trim();
    if (text.isEmpty) return 'Escribe la meta para poder guardar.';
    final v = _goalValue;
    if (v == null || v <= 0) return 'Escribe un número mayor que 0.';
    if (_type == MeasureType.rating && v > 5) {
      return 'La valoración va de 1 a 5.';
    }
    return null;
  }

  bool get _valid => _name.text.trim().isNotEmpty && _goalError == null;

  Future<void> _save() async {
    final c = HabitScope.read(context);
    final unit = switch (_type) {
      MeasureType.duration => 'min',
      MeasureType.count =>
        _unit.text.trim().isEmpty ? 'veces' : _unit.text.trim(),
      MeasureType.quantity => _unit.text.trim(),
      _ => '',
    };
    final base =
        widget.habit ?? Habit(name: '', startDate: _startStamp(), type: _type);
    final habit = Habit(
      id: base.id,
      name: _name.text.trim(),
      icon: _icon,
      type: _type,
      unit: unit,
      goal: _goalValue,
      goalMode: _mode,
      goalPeriod: _period,
      startDate: _editing ? _startForEdit() : _startStamp(),
      timerStart: base.timerStart,
      sortOrder: base.sortOrder,
      reminderMinutes: _remind
          ? _remindTime.hour * 60 + _remindTime.minute
          : null,
    );
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    await c.saveHabit(habit);
    nav.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(_editing ? 'Cambios guardados' : 'Hábito creado'),
        ),
      );
  }

  /// "Tiempo sin hacerlo" conserva la hora si empieza hoy; el resto, solo el día.
  DateTime _startStamp() => _type == MeasureType.abstain
      ? (sameDay(_start, DateTime.now()) ? DateTime.now() : dateOnly(_start))
      : dateOnly(_start);

  DateTime _startForEdit() => sameDay(_start, widget.habit!.startDate)
      ? widget.habit!.startDate
      : _startStamp();

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (d != null) setState(() => _start = d);
  }

  Future<void> _toggleReminder(bool on) async {
    setState(() => _remind = on);
    if (on) await ensureNotificationPermission(context);
  }

  Future<void> _pickRemindTime() async {
    final t = await showTimePicker(context: context, initialTime: _remindTime);
    if (t != null) setState(() => _remindTime = t);
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(context: context, initialTime: _goalTime);
    if (t != null) setState(() => _goalTime = t);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final t = context.tokens;
    final showUnit =
        _type == MeasureType.count || _type == MeasureType.quantity;
    final canChoosePeriod =
        _type == MeasureType.check ||
        _type == MeasureType.count ||
        _type == MeasureType.quantity ||
        _type == MeasureType.duration;
    final canChooseMode =
        _type == MeasureType.count ||
        _type == MeasureType.quantity ||
        _type == MeasureType.duration ||
        _type == MeasureType.timeOfDay;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _editing ? 'Editar hábito' : 'Nuevo hábito',
          style: text.titleMedium?.copyWith(fontSize: 17),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: Space.md),
            child: TextButton(
              onPressed: _valid ? _save : null,
              child: const Text('Guardar'),
            ),
          ),
        ],
      ),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            Space.lg,
            Space.xs,
            Space.lg,
            Space.xxl,
          ),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.xs),
              child: Semantics(
                label: 'Nombre del hábito',
                textField: true,
                child: TextField(
                  controller: _name,
                  autofocus: !_editing,
                  textCapitalization: TextCapitalization.sentences,
                  style: const TextStyle(
                    fontFamily: 'InterDisplay',
                    fontSize: 34,
                    height: 1.15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -1.2,
                  ),
                  decoration: InputDecoration(
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    hintText: 'Nombre del hábito',
                    hintStyle: TextStyle(color: t.lineStrong),
                    helperText: _name.text.trim().isEmpty
                        ? 'Escribe un nombre para poder guardar.'
                        : null,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ),
            if (!_editing) ...[
              const SizedBox(height: Space.md),
              Wrap(
                spacing: Space.xs,
                runSpacing: Space.xs,
                children: [
                  for (final s in _suggestions)
                    _SuggestionChip(
                      suggestion: s,
                      selected: _name.text.trim() == s.name,
                      onTap: () => _applySuggestion(s),
                    ),
                ],
              ),
            ],
            const SizedBox(height: Space.lg),
            _FormCard(
              title: '¿Cómo lo mides?',
              child: _editing
                  ? Text(
                      '${_type.label}. El tipo no se puede cambiar una vez creado el hábito.',
                      style: text.bodySmall,
                    )
                  : _TypeGrid(
                      selected: _type,
                      onSelected: (m) => setState(() {
                        _type = m;
                        _normalize();
                      }),
                    ),
            ),
            _FormCard(
              title: 'Icono',
              child: Wrap(
                spacing: Space.xs,
                runSpacing: Space.xs,
                children: [
                  for (final entry in habitIcons.entries)
                    Pressable(
                      minSize: 48,
                      label: 'Icono ${entry.key}',
                      selected: _icon == entry.key,
                      onTap: () => setState(() => _icon = entry.key),
                      child: AnimatedContainer(
                        duration: motion(context, 120),
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: _icon == entry.key ? t.ink : t.subtle,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          entry.value,
                          size: 20,
                          color: _icon == entry.key ? t.onInk : t.ink,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (showUnit)
              _FormCard(
                title: 'Unidad',
                child: TextField(
                  controller: _unit,
                  decoration: InputDecoration(
                    hintText: _type == MeasureType.count
                        ? 'veces'
                        : 'km, páginas, litros…',
                  ),
                ),
              ),
            _FormCard(
              title: 'Meta',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _type == MeasureType.abstain
                              ? 'Fijar un objetivo de días sin hacerlo'
                              : 'Fijar una meta',
                          style: text.bodyMedium,
                        ),
                      ),
                      Switch(
                        value: _hasGoal,
                        onChanged: (v) => setState(() => _hasGoal = v),
                      ),
                    ],
                  ),
                  if (_hasGoal) ...[
                    const SizedBox(height: Space.sm),
                    if (canChooseMode) ...[
                      SegmentedButton<GoalMode>(
                        showSelectedIcon: false,
                        segments: [
                          for (final m in GoalMode.values)
                            ButtonSegment(value: m, label: Text(m.label)),
                        ],
                        selected: {_mode},
                        onSelectionChanged: (s) =>
                            setState(() => _mode = s.first),
                      ),
                      const SizedBox(height: Space.md),
                    ],
                    if (_type == MeasureType.timeOfDay)
                      OutlinedButton.icon(
                        onPressed: _pickTime,
                        icon: const Icon(LucideIcons.clock),
                        label: Text(
                          '${_mode == GoalMode.atMost ? 'Antes de' : 'Después de'} ${formatClockMinutes((_goalTime.hour * 60 + _goalTime.minute).toDouble())}',
                        ),
                      )
                    else
                      TextField(
                        controller: _goal,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          errorText: _goal.text.trim().isEmpty
                              ? null
                              : _goalError,
                          helperText: _goal.text.trim().isEmpty
                              ? _goalError
                              : null,
                          hintText: _type == MeasureType.rating ? '1 a 5' : '0',
                          suffixText: switch (_type) {
                            MeasureType.duration => 'min',
                            MeasureType.abstain => 'días',
                            MeasureType.check => 'veces',
                            MeasureType.rating => 'de 5',
                            _ => _unit.text.trim(),
                          },
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    if (canChoosePeriod) ...[
                      const SizedBox(height: Space.md),
                      SegmentedButton<GoalPeriod>(
                        showSelectedIcon: false,
                        segments: [
                          for (final p in GoalPeriod.values)
                            if (_type != MeasureType.check ||
                                p != GoalPeriod.day)
                              ButtonSegment(value: p, label: Text(p.label)),
                        ],
                        selected: {_period},
                        onSelectionChanged: (s) =>
                            setState(() => _period = s.first),
                      ),
                    ],
                  ],
                ],
              ),
            ),
            _FormCard(
              title: 'Recordatorio',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Avisarme cada día',
                          style: text.bodyMedium,
                        ),
                      ),
                      Switch(value: _remind, onChanged: _toggleReminder),
                    ],
                  ),
                  if (_remind) ...[
                    const SizedBox(height: Space.sm),
                    OutlinedButton.icon(
                      onPressed: _pickRemindTime,
                      icon: const Icon(LucideIcons.bell),
                      label: Text(
                        formatClockMinutes(
                          (_remindTime.hour * 60 + _remindTime.minute)
                              .toDouble(),
                        ),
                      ),
                    ),
                    const SizedBox(height: Space.sm),
                    Text(
                      'Si ya lo registraste ese día, no te aviso.',
                      style: text.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
            _FormCard(
              title: _type == MeasureType.abstain
                  ? 'Sin hacerlo desde'
                  : 'Empieza el',
              child: OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(LucideIcons.calendar),
                label: Text(
                  sameDay(_start, DateTime.now()) ? 'Hoy' : longDate(_start),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Rellena nombre, icono y tipo con una sugerencia.
  void _applySuggestion(_Suggestion s) {
    setState(() {
      _name.text = s.name;
      _name.selection = TextSelection.collapsed(offset: s.name.length);
      _icon = s.icon;
      _type = s.type;
      if (s.unit != null) _unit.text = s.unit!;
      _normalize();
    });
  }
}

/// Atajo para crear hábitos frecuentes con un toque.
class _Suggestion {
  const _Suggestion(this.name, this.icon, this.type, [this.unit]);
  final String name, icon;
  final MeasureType type;
  final String? unit;
}

const _suggestions = [
  _Suggestion('Beber agua', 'droplet', MeasureType.count, 'vasos'),
  _Suggestion('Ejercicio', 'dumbbell', MeasureType.duration),
  _Suggestion('Leer', 'book-open', MeasureType.duration),
  _Suggestion('Meditar', 'brain', MeasureType.check),
  _Suggestion('Dormir temprano', 'moon', MeasureType.timeOfDay),
  _Suggestion('Caminar', 'footprints', MeasureType.quantity, 'km'),
  _Suggestion('Diario', 'pen-line', MeasureType.check),
  _Suggestion('Vitaminas', 'pill', MeasureType.check),
  _Suggestion('Ahorrar', 'wallet', MeasureType.check),
  _Suggestion('Comer sano', 'salad', MeasureType.check),
];

class _SuggestionChip extends StatelessWidget {
  const _SuggestionChip({
    required this.suggestion,
    required this.selected,
    required this.onTap,
  });
  final _Suggestion suggestion;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final fg = selected ? t.onInk : t.ink;
    return Pressable(
      minSize: 44,
      selected: selected,
      label: 'Sugerencia: ${suggestion.name}',
      onTap: onTap,
      child: Container(
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: Space.md),
        decoration: BoxDecoration(
          color: selected ? t.ink : t.card,
          borderRadius: Radii.controlAll,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(habitIconData(suggestion.icon), size: 15, color: fg),
            const SizedBox(width: 6),
            Text(
              suggestion.name,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Sección del formulario: tarjeta blanca con título.
class _FormCard extends StatelessWidget {
  const _FormCard({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: Space.md),
      padding: const EdgeInsets.all(Space.xl - 4),
      decoration: BoxDecoration(
        color: context.tokens.card,
        borderRadius: Radii.cardAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: Space.md),
          child,
        ],
      ),
    );
  }
}

const _typeIcons = {
  MeasureType.check: LucideIcons.circleCheck,
  MeasureType.count: LucideIcons.hash,
  MeasureType.quantity: LucideIcons.ruler,
  MeasureType.duration: LucideIcons.timer,
  MeasureType.abstain: LucideIcons.hourglass,
  MeasureType.rating: LucideIcons.star,
  MeasureType.timeOfDay: LucideIcons.clock,
};

class _TypeGrid extends StatelessWidget {
  const _TypeGrid({required this.selected, required this.onSelected});
  final MeasureType selected;
  final ValueChanged<MeasureType> onSelected;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final m in MeasureType.values)
              Pressable(
                minSize: 48,
                selected: m == selected,
                label: '${m.label}. ${m.description}',
                haptic: true,
                onTap: () => onSelected(m),
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: m == selected ? t.ink : null,
                    borderRadius: Radii.controlAll,
                    border: m == selected ? null : Border.all(color: t.line),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _typeIcons[m],
                        size: 18,
                        color: m == selected ? t.onInk : t.ink,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        m.label,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: m == selected ? t.onInk : t.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          selected.description,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

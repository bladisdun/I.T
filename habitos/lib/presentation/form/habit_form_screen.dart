import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/habit_scope.dart';
import '../../core/dates.dart';
import '../../core/theme.dart';
import '../../domain/habit.dart';
import '../../domain/measure_type.dart';
import '../../domain/value_format.dart';
import '../widgets/common.dart';
import '../widgets/pressable.dart';

void openHabitForm(BuildContext context, {Habit? habit}) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => HabitFormScreen(habit: habit),
    ),
  );
}

const _emojis = [
  '✨',
  '💧',
  '🏃',
  '🧘',
  '📚',
  '✍️',
  '💤',
  '🥗',
  '🍎',
  '💪',
  '🚶',
  '🚴',
  '🏊',
  '🎸',
  '🎨',
  '💻',
  '🧹',
  '🪴',
  '☀️',
  '🌙',
  '🧠',
  '💊',
  '🦷',
  '🧴',
  '☕',
  '🚭',
  '🍷',
  '📵',
  '🍬',
  '🛍️',
  '🎮',
  '📱',
  '😊',
  '❤️',
  '💰',
  '🙏',
  '🎯',
];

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

  late String _emoji = widget.habit?.emoji ?? _emojis.first;
  late int _color = widget.habit?.colorIndex ?? 0;
  late MeasureType _type = widget.habit?.type ?? MeasureType.check;
  late bool _hasGoal = widget.habit?.goal != null;
  late GoalMode _mode = widget.habit?.goalMode ?? GoalMode.atLeast;
  late GoalPeriod _period = widget.habit?.goalPeriod ?? GoalPeriod.day;
  late DateTime _start = widget.habit?.startDate ?? DateTime.now();
  TimeOfDay _goalTime = const TimeOfDay(hour: 7, minute: 0);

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
      emoji: _emoji,
      colorIndex: _color,
      type: _type,
      unit: unit,
      goal: _goalValue,
      goalMode: _mode,
      goalPeriod: _period,
      startDate: _editing ? _startForEdit() : _startStamp(),
      timerStart: base.timerStart,
      sortOrder: base.sortOrder,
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

  Future<void> _pickTime() async {
    final t = await showTimePicker(context: context, initialTime: _goalTime);
    if (t != null) setState(() => _goalTime = t);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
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
            padding: const EdgeInsets.only(right: 12),
            child: TextButton(
              onPressed: _valid ? _save : null,
              child: const Text(
                'Guardar',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
          children: [
            _label(context, 'Nombre', first: true),
            TextField(
              controller: _name,
              autofocus: !_editing,
              textCapitalization: TextCapitalization.sentences,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              decoration: InputDecoration(
                hintText: 'Nombre del hábito',
                helperText: _name.text.trim().isEmpty
                    ? 'Escribe un nombre para poder guardar.'
                    : null,
              ),
              onChanged: (_) => setState(() {}),
            ),
            _label(context, '¿Cómo lo mides?'),
            if (_editing)
              Text(
                '${_type.label}. El tipo no se puede cambiar una vez creado el hábito.',
                style: text.bodySmall,
              )
            else
              _TypeGrid(
                selected: _type,
                onSelected: (m) => setState(() {
                  _type = m;
                  _normalize();
                }),
              ),
            _label(context, 'Icono'),
            Wrap(
              spacing: 2,
              runSpacing: 2,
              children: [
                for (final e in _emojis)
                  Pressable(
                    minSize: 44,
                    label: 'Icono $e',
                    selected: _emoji == e,
                    onTap: () => setState(() => _emoji = e),
                    child: Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _emoji == e
                            ? tint(context, habitColor(_color), .18)
                            : context.tokens.subtle,
                        borderRadius: BorderRadius.circular(10),
                        border: _emoji == e
                            ? Border.all(color: habitColor(_color), width: 1.5)
                            : null,
                      ),
                      child: Text(e, style: const TextStyle(fontSize: 20)),
                    ),
                  ),
              ],
            ),
            _label(context, 'Color'),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                for (var i = 0; i < habitColors.length; i++)
                  Pressable(
                    minSize: 44,
                    selected: _color == i,
                    label: 'Color ${i + 1}',
                    onTap: () => setState(() => _color = i),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: habitColors[i],
                        shape: BoxShape.circle,
                      ),
                      child: _color == i
                          ? Icon(
                              LucideIcons.check,
                              size: 18,
                              color: readableOn(habitColors[i]),
                            )
                          : null,
                    ),
                  ),
              ],
            ),
            if (showUnit) ...[
              _label(context, 'Unidad'),
              TextField(
                controller: _unit,
                decoration: InputDecoration(
                  hintText: _type == MeasureType.count
                      ? 'veces'
                      : 'km, páginas, litros…',
                ),
              ),
            ],
            _label(context, 'Meta'),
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
              const SizedBox(height: 8),
              if (canChooseMode)
                SegmentedButton<GoalMode>(
                  showSelectedIcon: false,
                  segments: [
                    for (final m in GoalMode.values)
                      ButtonSegment(value: m, label: Text(m.label)),
                  ],
                  selected: {_mode},
                  onSelectionChanged: (s) => setState(() => _mode = s.first),
                ),
              if (canChooseMode) const SizedBox(height: 12),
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
                    errorText: _goal.text.trim().isEmpty ? null : _goalError,
                    helperText: _goal.text.trim().isEmpty ? _goalError : null,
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
                const SizedBox(height: 12),
                SegmentedButton<GoalPeriod>(
                  showSelectedIcon: false,
                  segments: [
                    for (final p in GoalPeriod.values)
                      if (_type != MeasureType.check || p != GoalPeriod.day)
                        ButtonSegment(value: p, label: Text(p.label)),
                  ],
                  selected: {_period},
                  onSelectionChanged: (s) => setState(() => _period = s.first),
                ),
              ],
            ],
            _label(
              context,
              _type == MeasureType.abstain ? 'Sin hacerlo desde' : 'Empieza el',
            ),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(LucideIcons.calendar),
              label: Text(
                sameDay(_start, DateTime.now()) ? 'Hoy' : longDate(_start),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(BuildContext context, String s, {bool first = false}) =>
      Padding(
        padding: EdgeInsets.only(top: first ? 8 : 28, bottom: 10),
        child: Text(s, style: Theme.of(context).textTheme.titleMedium),
      );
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
                    color: m == selected ? t.ink : t.subtle,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _typeIcons[m],
                        size: 18,
                        color: m == selected ? t.bg : t.muted,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        m.label,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: m == selected ? t.bg : t.ink,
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

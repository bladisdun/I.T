import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/habit_controller.dart';
import '../../application/habit_scope.dart';
import '../../core/dates.dart';
import '../../core/theme.dart';
import '../../domain/habit.dart';
import '../detail/habit_detail_screen.dart';
import '../form/habit_form_screen.dart';
import '../reminders/reminders_screen.dart';
import '../widgets/common.dart';
import '../widgets/floating_nav.dart';
import '../widgets/habit_tile.dart';
import '../widgets/pressable.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  DateTime? _selected;

  @override
  Widget build(BuildContext context) {
    final c = HabitScope.of(context);
    final day = _selected ?? c.today;
    final isToday = sameDay(day, c.today);
    final habits = _activeOn(c, day);
    final done = habits.where((h) => c.logOf(h).resultOn(day).done).length;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.only(bottom: floatingNavInset),
        children: [
          PageHeader(
            title: isToday ? 'Hoy' : _weekdayName(day),
            subtitle: longDate(day),
            actions: const [_MenuButton()],
          ),
          if (!c.isEmpty) ...[
            capTextScale(
              _DayStrip(
                controller: c,
                selected: day,
                onSelect: (d) => setState(() => _selected = d),
              ),
            ),
            if (habits.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Space.lg,
                  Space.sm,
                  Space.lg,
                  Space.xs,
                ),
                child: capTextScale(
                  _SummaryCard(done: done, total: habits.length),
                  max: 1.2,
                ),
              ),
          ],
          if (c.isEmpty)
            _EmptyState(onCreate: () => openHabitForm(context))
          else ...[
            for (final h in habits)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Space.lg,
                  vertical: 6,
                ),
                child: HabitCard(
                  habit: h,
                  day: day,
                  onTap: () => openHabitDetail(context, h),
                ),
              ),
            if (habits.isEmpty)
              Padding(
                padding: const EdgeInsets.all(Space.page),
                child: Text(
                  'Ningún hábito estaba activo este día.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
          ],
        ],
      ),
    );
  }

  String _weekdayName(DateTime d) {
    final name = longDate(d).split(',').first;
    return name[0].toUpperCase() + name.substring(1);
  }
}

/// Hábitos con seguimiento ese día (ya habían empezado).
List<Habit> _activeOn(HabitController c, DateTime day) => [
  for (final h in c.habits)
    if (!dateOnly(h.startDate).isAfter(day)) h,
];

/// Cumplidos y pendientes del día con una barra de marcas.
class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.done, required this.total});
  final int done, total;

  static const _ticks = 30;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final filled = total == 0 ? 0 : (done / total * _ticks).round();
    Widget stat(String label, int value, CrossAxisAlignment align) => Column(
      crossAxisAlignment: align,
      children: [
        Text(
          label,
          style: text.bodySmall,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          '$value',
          style: const TextStyle(
            fontFamily: 'InterDisplay',
            fontSize: 40,
            height: 1.05,
            fontWeight: FontWeight.w700,
            letterSpacing: -1.5,
            fontFeatures: tabular,
          ),
        ),
      ],
    );
    return Semantics(
      label: '$done de $total hábitos cumplidos hoy',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.all(Space.xl - 4),
          decoration: BoxDecoration(color: t.card, borderRadius: Radii.cardAll),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: stat('Cumplidos', done, CrossAxisAlignment.start),
                  ),
                  const SizedBox(width: Space.md),
                  Flexible(
                    child: stat(
                      'Pendientes',
                      total - done,
                      CrossAxisAlignment.end,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Space.lg),
              Row(
                children: [
                  for (var i = 0; i < _ticks; i++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 1.2),
                        child: AnimatedContainer(
                          duration: motion(context, 260),
                          curve: easeOut,
                          height: 30,
                          decoration: BoxDecoration(
                            color: i < filled ? t.ink : t.dotEmpty,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Selector de día: píldoras con ✓ en los días completos.
class _DayStrip extends StatelessWidget {
  const _DayStrip({
    required this.controller,
    required this.selected,
    required this.onSelect,
  });
  final HabitController controller;
  final DateTime selected;
  final ValueChanged<DateTime> onSelect;

  bool _complete(DateTime d) {
    final active = _activeOn(controller, d);
    return active.isNotEmpty &&
        active.every((h) => controller.logOf(h).resultOn(d).done);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final today = controller.today;
    return SizedBox(
      height: 104,
      child: ListView.builder(
        reverse: true, // hoy queda a la derecha y se ve al abrir
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: Space.md),
        itemCount: 30,
        itemBuilder: (_, i) {
          final d = addDays(today, -i);
          final sel = sameDay(d, selected);
          final isToday = sameDay(d, today);
          final complete = _complete(d);
          final fg = sel ? t.onInk : t.ink;
          return Pressable(
            minSize: 52,
            selected: sel,
            haptic: true,
            label:
                '${longDate(d)}${isToday ? ', hoy' : ''}${complete ? ', completo' : ''}',
            onTap: () => onSelect(d),
            child: AnimatedContainer(
              duration: motion(context, 180),
              curve: easeOut,
              width: 52,
              height: 88,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: sel ? t.ink : t.card,
                borderRadius: BorderRadius.circular(26),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    complete ? LucideIcons.circleCheck : LucideIcons.circle,
                    size: 16,
                    color: complete
                        ? fg
                        : (sel ? t.onInk.withValues(alpha: .4) : t.lineStrong),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    weekdayInitials[d.weekday - 1],
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: sel ? t.onInk.withValues(alpha: .7) : t.muted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${d.day}',
                    style: TextStyle(
                      fontFamily: 'InterDisplay',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      fontFeatures: tabular,
                      color: fg,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onCreate});
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.xl, Space.lg, 0),
      child: Container(
        padding: const EdgeInsets.all(Space.xl),
        decoration: BoxDecoration(color: t.card, borderRadius: Radii.cardAll),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(LucideIcons.sprout, size: 32, color: t.muted),
            const SizedBox(height: Space.lg),
            Text(
              'Aún no tienes hábitos',
              style: text.titleMedium?.copyWith(fontSize: 18),
            ),
            const SizedBox(height: Space.sm),
            Text(
              'Crea el primero y elige cómo medirlo: sí o no, veces, cantidad, '
              'tiempo haciendo algo o tiempo sin hacerlo.',
              style: text.bodySmall?.copyWith(fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: Space.xl),
            FilledButton(
              onPressed: onCreate,
              child: const Text('Crear hábito'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  const _MenuButton();

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'Más opciones',
      icon: const Icon(LucideIcons.ellipsis, size: 22),
      onSelected: (v) async {
        final c = HabitScope.read(context);
        if (v == 'reminders') {
          openReminders(context);
        } else if (v == 'export') {
          await Clipboard.setData(ClipboardData(text: c.exportBackup()));
          if (context.mounted) {
            showMessage(
              context,
              'Copia de seguridad copiada. Pégala en una nota o en un chat contigo.',
            );
          }
        } else {
          final data = await Clipboard.getData(Clipboard.kTextPlain);
          if (!context.mounted) return;
          final ok = await confirm(
            context,
            title: '¿Restaurar copia de seguridad?',
            body: 'Se reemplazan todos los hábitos y registros actuales por los del portapapeles.',
            action: 'Restaurar',
            destructive: true,
          );
          if (!ok || !context.mounted) return;
          try {
            await c.importBackup(data?.text ?? '');
            if (context.mounted) showMessage(context, 'Copia restaurada.');
          } on FormatException catch (e) {
            if (context.mounted) {
              showMessage(
                context,
                '${e.message} Copia primero el texto completo de la copia de seguridad.',
              );
            }
          }
        }
      },
      itemBuilder: (_) => const [
        PopupMenuItem(value: 'reminders', child: Text('Recordatorios')),
        PopupMenuItem(
          value: 'export',
          child: Text('Copiar copia de seguridad'),
        ),
        PopupMenuItem(
          value: 'import',
          child: Text('Restaurar desde el portapapeles'),
        ),
      ],
    );
  }
}

import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/habit_scope.dart';
import '../../core/dates.dart';
import '../../core/theme.dart';
import '../detail/habit_detail_screen.dart';
import '../form/habit_form_screen.dart';
import '../widgets/common.dart';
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
    final t = context.tokens;
    final day = _selected ?? c.today;
    final isToday = sameDay(day, c.today);
    final habits = [
      for (final h in c.habits)
        if (!dateOnly(h.startDate).isAfter(day)) h,
    ];
    final done = habits.where((h) => c.logOf(h).resultOn(day).done).length;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.only(bottom: Space.xl),
        children: [
          PageHeader(
            title: isToday ? 'Hoy' : _weekdayName(day),
            subtitle: habits.isEmpty
                ? longDate(day)
                : '${longDate(day)}  ·  $done de ${habits.length} cumplidos',
            actions: [
              IconButton(
                tooltip: 'Nuevo hábito',
                icon: const Icon(LucideIcons.plus, size: 22),
                onPressed: () => openHabitForm(context),
              ),
              const _MenuButton(),
            ],
          ),
          if (!c.isEmpty) ...[
            capTextScale(
              _DayStrip(
                selected: day,
                today: c.today,
                onSelect: (d) => setState(() => _selected = d),
              ),
            ),
            if (habits.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Space.page,
                  Space.xs,
                  Space.page,
                  Space.sm,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(1),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: done / habits.length),
                    duration: motion(context, 260),
                    curve: easeOut,
                    builder: (_, v, _) => LinearProgressIndicator(
                      value: v,
                      minHeight: 2,
                      backgroundColor: t.line,
                      color: t.accent,
                    ),
                  ),
                ),
              ),
          ],
          if (c.isEmpty)
            _EmptyState(onCreate: () => openHabitForm(context))
          else ...[
            for (final h in habits)
              HabitTile(
                habit: h,
                day: day,
                onTap: () => openHabitDetail(context, h),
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

class _DayStrip extends StatelessWidget {
  const _DayStrip({
    required this.selected,
    required this.today,
    required this.onSelect,
  });
  final DateTime selected, today;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return SizedBox(
      height: 84,
      child: ListView.builder(
        reverse: true, // hoy queda a la derecha y se ve al abrir
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: Space.md),
        itemCount: 30,
        itemBuilder: (_, i) {
          final d = addDays(today, -i);
          final sel = sameDay(d, selected);
          final isToday = sameDay(d, today);
          return Pressable(
            minSize: 48,
            selected: sel,
            haptic: true,
            label: '${longDate(d)}${isToday ? ', hoy' : ''}',
            onTap: () => onSelect(d),
            child: AnimatedContainer(
              duration: motion(context, 150),
              curve: easeOut,
              width: 46,
              height: 70,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: sel ? t.ink : Colors.transparent,
                borderRadius: Radii.controlAll,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    weekdayInitials[d.weekday - 1],
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: sel ? t.bg.withValues(alpha: .7) : t.muted,
                    ),
                  ),
                  const SizedBox(height: Space.xs),
                  Text(
                    '${d.day}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      fontFeatures: tabular,
                      color: sel ? t.bg : t.ink,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isToday
                          ? (sel ? t.bg : t.accent)
                          : Colors.transparent,
                      shape: BoxShape.circle,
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Space.page,
        Space.xxl + Space.lg,
        Space.page,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(LucideIcons.sprout, size: 32, color: context.tokens.muted),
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
          FilledButton(onPressed: onCreate, child: const Text('Crear hábito')),
        ],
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
        if (v == 'export') {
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

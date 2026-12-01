import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/habit_scope.dart';
import '../../core/dates.dart';
import '../../core/theme.dart';
import '../detail/habit_detail_screen.dart';
import '../form/habit_form_screen.dart';
import '../widgets/common.dart';
import '../widgets/habit_tile.dart';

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
    final habits = [
      for (final h in c.habits)
        if (!dateOnly(h.startDate).isAfter(day)) h,
    ];
    final done = habits.where((h) => c.logOf(h).resultOn(day).done).length;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          PageHeader(
            title: isToday ? 'Hoy' : _shortLabel(day),
            subtitle: habits.isEmpty
                ? longDate(day)
                : '${longDate(day)}  ·  $done de ${habits.length} cumplidos',
            actions: [
              IconButton(
                tooltip: 'Nuevo hábito',
                icon: const Icon(Icons.add),
                onPressed: () => openHabitForm(context),
              ),
              _MenuButton(),
            ],
          ),
          _DayStrip(
            selected: day,
            today: c.today,
            onSelect: (d) => setState(() => _selected = d),
          ),
          if (habits.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: done / habits.length,
                  minHeight: 3,
                  backgroundColor: context.tokens.hairline,
                  color: context.tokens.ink,
                ),
              ),
            ),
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
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Ningún hábito estaba activo este día.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            const SizedBox(height: 4),
            InkWell(
              onTap: () => openHabitForm(context),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    Icon(Icons.add, size: 20, color: context.tokens.muted),
                    const SizedBox(width: 12),
                    Text(
                      'Nuevo hábito',
                      style: TextStyle(
                        color: context.tokens.muted,
                        fontSize: 14.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _shortLabel(DateTime d) =>
      longDate(d)
          .split(',')
          .first
          .replaceFirstMapped(RegExp(r'^.'), (m) => m[0]!.toUpperCase());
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
      height: 64,
      child: ListView.builder(
        reverse: true, // hoy queda a la derecha y se ve al abrir
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        itemCount: 30,
        itemBuilder: (_, i) {
          final d = addDays(today, -i);
          final sel = sameDay(d, selected);
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onSelect(d),
            child: Container(
              width: 44,
              margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 6),
              decoration: BoxDecoration(
                color: sel ? t.ink : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    weekdayInitials[d.weekday - 1],
                    style: TextStyle(
                      fontSize: 11.5,
                      color: sel ? t.bg : t.muted,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${d.day}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: sel ? t.bg : t.ink,
                    ),
                  ),
                  if (sameDay(d, today) && !sel)
                    Container(
                      margin: const EdgeInsets.only(top: 2),
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        color: t.ink,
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 48, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('🌱', style: TextStyle(fontSize: 40)),
          const SizedBox(height: 12),
          Text(
            'Aún no tienes hábitos',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 6),
          Text(
            'Crea el primero y elige cómo medirlo: sí o no, veces, cantidad, '
            'tiempo haciendo algo o tiempo sin hacerlo.',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(fontSize: 14, height: 1.4),
          ),
          const SizedBox(height: 20),
          FilledButton(onPressed: onCreate, child: const Text('Crear hábito')),
        ],
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'Más opciones',
      icon: const Icon(Icons.more_horiz),
      color: context.tokens.bg,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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

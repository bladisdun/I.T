import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/habit_scope.dart';
import '../../application/reminders_scope.dart';
import '../../core/theme.dart';
import '../../domain/value_format.dart';
import '../form/habit_form_screen.dart';
import '../widgets/common.dart';
import '../widgets/notification_permission.dart';
import '../widgets/pressable.dart';

void openReminders(BuildContext context) {
  Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => const RemindersScreen()));
}

/// Recordatorios: permiso de notificaciones, repaso del día y avisos por hábito.
class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen>
    with WidgetsBindingObserver {
  bool? _granted;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Al volver de los ajustes del sistema el permiso puede haber cambiado.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    final granted = await RemindersScope.of(context).service
        .permissionGranted();
    if (mounted) setState(() => _granted = granted);
  }

  Future<void> _allow() async {
    await ensureNotificationPermission(context);
    await _refresh();
  }

  Future<void> _toggleReview(bool on) async {
    final c = HabitScope.read(context);
    await c.saveReminders(c.reminders.copyWith(reviewEnabled: on));
    if (on && mounted) {
      await ensureNotificationPermission(context);
      await _refresh();
    }
  }

  Future<void> _pickReviewTime() async {
    final c = HabitScope.read(context);
    final m = c.reminders.reviewMinutes;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: m ~/ 60, minute: m % 60),
    );
    if (t != null) {
      await c.saveReminders(
        c.reminders.copyWith(reviewMinutes: t.hour * 60 + t.minute),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = HabitScope.of(context);
    final service = RemindersScope.of(context).service;
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final review = c.reminders;
    final withReminder = [
      for (final h in c.habits)
        if (h.reminderMinutes != null) h,
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Recordatorios',
          style: text.titleMedium?.copyWith(fontSize: 17),
        ),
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
            _SectionCard(
              title: 'Notificaciones',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        _granted == true
                            ? LucideIcons.bell
                            : LucideIcons.bellOff,
                        size: 20,
                        color: t.ink,
                      ),
                      const SizedBox(width: Space.md),
                      Expanded(
                        child: Text(
                          !service.supported
                              ? 'Este dispositivo no envía notificaciones (la vista web no las admite).'
                              : _granted == null
                              ? 'Comprobando…'
                              : _granted!
                              ? 'Activadas: recibirás tus avisos.'
                              : 'Desactivadas: no recibirás avisos hasta que las permitas.',
                          style: text.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                  if (service.supported && _granted != null) ...[
                    const SizedBox(height: Space.lg),
                    if (!_granted!)
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(48),
                              ),
                              onPressed: _allow,
                              child: const Text('Permitir'),
                            ),
                          ),
                          const SizedBox(width: Space.sm),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: service.openSystemSettings,
                              child: const Text('Ajustes'),
                            ),
                          ),
                        ],
                      )
                    else
                      OutlinedButton.icon(
                        onPressed: service.showTest,
                        icon: const Icon(LucideIcons.send),
                        label: const Text('Enviar una de prueba'),
                      ),
                  ],
                ],
              ),
            ),
            _SectionCard(
              title: 'Repaso del día',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Un aviso al final del día',
                          style: text.bodyMedium,
                        ),
                      ),
                      Switch(
                        value: review.reviewEnabled,
                        onChanged: _toggleReview,
                      ),
                    ],
                  ),
                  Text(
                    'Te dice cuántos hábitos faltan por registrar. Si ya los registraste todos, ese día no te avisa.',
                    style: text.bodySmall,
                  ),
                  if (review.reviewEnabled) ...[
                    const SizedBox(height: Space.lg),
                    OutlinedButton.icon(
                      onPressed: _pickReviewTime,
                      icon: const Icon(LucideIcons.clock),
                      label: Text(
                        formatClockMinutes(review.reviewMinutes.toDouble()),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            _SectionCard(
              title: 'Avisos por hábito',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (withReminder.isEmpty)
                    Text(
                      'Ningún hábito tiene aviso. Actívalo al crear o editar un hábito, en "Recordatorio".',
                      style: text.bodySmall,
                    )
                  else
                    for (final h in withReminder)
                      Pressable(
                        expand: true,
                        minSize: 52,
                        label:
                            '${h.name}, aviso a las ${formatClockMinutes(h.reminderMinutes!.toDouble())}. Editar',
                        onTap: () => openHabitForm(context, habit: h),
                        child: Row(
                          children: [
                            HabitIcon(h.icon, size: 36),
                            const SizedBox(width: Space.md),
                            Expanded(
                              child: Text(
                                h.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.titleMedium,
                              ),
                            ),
                            Text(
                              formatClockMinutes(h.reminderMinutes!.toDouble()),
                              style: TextStyle(
                                fontSize: 14,
                                color: t.muted,
                                fontFeatures: tabular,
                              ),
                            ),
                          ],
                        ),
                      ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.sm),
              child: Text(
                'Los avisos pueden retrasarse unos minutos si el teléfono está en ahorro de batería.',
                style: text.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});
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

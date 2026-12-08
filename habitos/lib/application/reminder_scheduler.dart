import 'dart:async';

import 'package:flutter/widgets.dart';

import '../domain/reminder_planner.dart';
import 'habit_controller.dart';
import 'notification_service.dart';

/// Mantiene la agenda de avisos al día: la recalcula cuando cambian los
/// hábitos, los registros o los ajustes, y al volver a abrir la app (para
/// cambiar de día). Un registro hecho antes de la hora quita el aviso de hoy.
class ReminderScheduler with WidgetsBindingObserver {
  ReminderScheduler(
    this._controller,
    this.service, {
    DateTime Function()? clock,
    this.debounce = const Duration(milliseconds: 400),
    this.observeLifecycle = true,
  }) : _clock = clock ?? DateTime.now;

  final HabitController _controller;
  final NotificationService service;
  final DateTime Function() _clock;
  final Duration debounce;
  final bool observeLifecycle;
  Timer? _timer;
  var _started = false;

  /// Última agenda enviada al sistema.
  List<PlannedReminder> lastPlan = const [];

  void start() {
    if (_started) return;
    _started = true;
    _controller.addListener(_schedule);
    if (observeLifecycle) WidgetsBinding.instance.addObserver(this);
    _schedule();
  }

  void dispose() {
    _timer?.cancel();
    if (_started) {
      _controller.removeListener(_schedule);
      if (observeLifecycle) WidgetsBinding.instance.removeObserver(this);
    }
  }

  void _schedule() {
    _timer?.cancel();
    _timer = Timer(debounce, sync);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _schedule();
  }

  /// Recalcula y reprograma ahora mismo.
  Future<void> sync() async {
    if (!service.supported) return;
    lastPlan = ReminderPlanner.plan(
      habits: _controller.habits,
      logOf: _controller.logOf,
      settings: _controller.reminders,
      now: _clock(),
    );
    try {
      await service.replaceAll(lastPlan);
    } catch (e) {
      // Sin permiso o sin canal: los avisos no se programan, pero la app sigue.
      debugPrint('No se pudieron programar los recordatorios: $e');
    }
  }
}

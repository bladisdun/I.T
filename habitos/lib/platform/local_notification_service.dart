import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../application/notification_service.dart';
import '../domain/reminder_planner.dart';

/// Notificaciones locales de Android con `flutter_local_notifications`.
/// Se programan en el propio teléfono: no hace falta internet ni servidor.
class LocalNotificationService implements NotificationService {
  final _plugin = FlutterLocalNotificationsPlugin();

  static const _channelId = 'habit_reminders';
  static const _icon = 'ic_notification';

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId,
      'Recordatorios de hábitos',
      channelDescription: 'Avisos para registrar y cumplir tus hábitos.',
      importance: Importance.high,
      priority: Priority.high,
      icon: _icon,
    ),
  );

  @override
  bool get supported => defaultTargetPlatform == TargetPlatform.android;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<void> init() async {
    if (!supported) return;
    // Las horas se programan en la zona horaria del teléfono.
    tz_data.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (e) {
      debugPrint('No se pudo leer la zona horaria, se usa UTC: $e');
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(_icon),
      ),
    );
  }

  @override
  Future<bool> permissionGranted() async =>
      await _android?.areNotificationsEnabled() ?? false;

  @override
  Future<bool> requestPermission() async =>
      await _android?.requestNotificationsPermission() ?? false;

  @override
  Future<void> replaceAll(List<PlannedReminder> reminders) async {
    if (!supported) return;
    await _plugin.cancelAllPendingNotifications();
    for (final r in reminders) {
      await _plugin.zonedSchedule(
        id: r.id,
        title: r.title,
        body: r.body,
        scheduledDate: tz.TZDateTime(
          tz.local,
          r.at.year,
          r.at.month,
          r.at.day,
          r.at.hour,
          r.at.minute,
        ),
        notificationDetails: _details,
        // Sin alarma exacta: no requiere un permiso especial; puede retrasarse
        // unos minutos con el ahorro de batería.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: r.repeatsDaily
            ? DateTimeComponents.time
            : null,
      );
    }
  }

  @override
  Future<void> showTest() => _plugin.show(
    id: ReminderPlanner.testId,
    title: 'Notificación de prueba',
    body: 'Si ves esto, los recordatorios funcionan.',
    notificationDetails: _details,
  );

  @override
  Future<void> openSystemSettings() => _plugin.openAppNotificationSettings();
}

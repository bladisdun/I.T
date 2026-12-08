import '../application/notification_service.dart';
import '../domain/reminder_planner.dart';

/// Simula las notificaciones para la vista previa web: empieza sin permiso y
/// lo concede al pedirlo. No muestra nada. No se usa en el teléfono.
class PreviewNotificationService implements NotificationService {
  bool _granted = false;

  @override
  bool get supported => true;
  @override
  Future<void> init() async {}
  @override
  Future<bool> permissionGranted() async => _granted;
  @override
  Future<bool> requestPermission() async => _granted = true;
  @override
  Future<void> replaceAll(List<PlannedReminder> reminders) async {}
  @override
  Future<void> showTest() async {}
  @override
  Future<void> openSystemSettings() async {}
}

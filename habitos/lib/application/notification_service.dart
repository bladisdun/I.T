import '../domain/reminder_planner.dart';

/// Lo que la app necesita de las notificaciones del sistema. La implementación
/// real usa `flutter_local_notifications`; en web y en las pruebas hay otras.
abstract interface class NotificationService {
  /// ¿Esta plataforma puede mostrar notificaciones?
  bool get supported;

  Future<void> init();

  /// ¿El usuario permite notificaciones de esta app?
  Future<bool> permissionGranted();

  /// Muestra el diálogo del sistema (Android 13+). Devuelve si quedó permitido.
  Future<bool> requestPermission();

  /// Sustituye toda la agenda por [reminders].
  Future<void> replaceAll(List<PlannedReminder> reminders);

  /// Muestra una notificación al instante, para comprobar que llegan.
  Future<void> showTest();

  /// Abre los ajustes de notificaciones de la app en el sistema.
  Future<void> openSystemSettings();
}

/// Plataformas sin notificaciones (web): no hace nada.
class NoopNotificationService implements NotificationService {
  @override
  bool get supported => false;
  @override
  Future<void> init() async {}
  @override
  Future<bool> permissionGranted() async => false;
  @override
  Future<bool> requestPermission() async => false;
  @override
  Future<void> replaceAll(List<PlannedReminder> reminders) async {}
  @override
  Future<void> showTest() async {}
  @override
  Future<void> openSystemSettings() async {}
}

import 'package:material_ui/material_ui.dart';

import '../../application/reminders_scope.dart';

/// Pide permiso de notificaciones (el sistema muestra su diálogo la primera vez).
/// Si queda denegado, avisa con un atajo a los ajustes del teléfono.
Future<bool> ensureNotificationPermission(BuildContext context) async {
  final service = RemindersScope.of(context).service;
  if (!service.supported) return false;
  if (await service.permissionGranted()) return true;
  final granted = await service.requestPermission();
  if (!granted && context.mounted) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 8),
          content: const Text(
            'Las notificaciones están desactivadas, así que no recibirás el aviso.',
          ),
          action: SnackBarAction(
            label: 'Ajustes',
            onPressed: service.openSystemSettings,
          ),
        ),
      );
  }
  return granted;
}

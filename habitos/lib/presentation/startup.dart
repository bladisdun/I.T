import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../application/app_deps.dart';
import '../core/theme.dart';

/// Abre los datos y muestra el estado de carga o de error antes de la app.
class Startup extends StatefulWidget {
  const Startup({super.key, required this.open});

  /// Abre los datos y las notificaciones.
  final Future<AppDeps> Function() open;

  @override
  State<Startup> createState() => _StartupState();
}

class _StartupState extends State<Startup> {
  late Future<AppDeps> _future = widget.open();

  void _retry() {
    final next = widget.open();
    setState(() {
      _future = next;
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppDeps>(
      future: _future,
      builder: (context, snap) {
        if (snap.hasData) {
          return HabitosApp(
            controller: snap.data!.controller,
            scheduler: snap.data!.scheduler,
          );
        }
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Hábitos',
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          home: Scaffold(
            body: SafeArea(
              child: Center(
                child: snap.hasError
                    ? _StartupError(onRetry: _retry)
                    : Semantics(
                        label: 'Cargando tus hábitos',
                        child: const SizedBox(
                          width: 28,
                          height: 28,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        ),
                      ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StartupError extends StatelessWidget {
  const _StartupError({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(LucideIcons.circleAlert, size: 36, color: context.tokens.over),
          const SizedBox(height: 14),
          Text(
            'No se pudieron abrir tus hábitos',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 6),
          Text(
            'Tus datos siguen guardados en el teléfono. Cierra otras apps si el '
            'almacenamiento está lleno y vuelve a intentarlo.',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(fontSize: 14, height: 1.4),
          ),
          const SizedBox(height: 20),
          FilledButton(onPressed: onRetry, child: const Text('Reintentar')),
        ],
      ),
    );
  }
}

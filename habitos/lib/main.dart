import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'application/habit_controller.dart';
import 'data/memory_habit_repository.dart';
import 'data/sqlite_habit_repository.dart';
import 'dev/demo_data.dart';
import 'presentation/startup.dart';

/// SQLite en el teléfono. En web (solo vista previa) se usa memoria; con
/// `--dart-define=DEMO=false` arranca vacía, sin datos de ejemplo.
Future<HabitController> _open() async {
  final controller = kIsWeb
      ? HabitController(MemoryHabitRepository())
      : HabitController(await SqliteHabitRepository.open());
  await controller.load();
  if (kIsWeb && const bool.fromEnvironment('DEMO', defaultValue: true)) {
    await seedDemoData(controller);
  }
  return controller;
}

void main() => runApp(const Startup(open: _open));

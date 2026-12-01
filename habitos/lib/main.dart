import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'application/habit_controller.dart';
import 'data/memory_habit_repository.dart';
import 'data/sqlite_habit_repository.dart';
import 'dev/demo_data.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // SQLite en el teléfono. En web (solo vista previa) se usa memoria con datos de ejemplo.
  final controller = kIsWeb
      ? HabitController(MemoryHabitRepository())
      : HabitController(await SqliteHabitRepository.open());
  await controller.load();
  if (kIsWeb) await seedDemoData(controller);
  runApp(HabitosApp(controller: controller));
}

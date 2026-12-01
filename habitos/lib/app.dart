import 'package:material_ui/material_ui.dart';

import 'application/habit_controller.dart';
import 'application/habit_scope.dart';
import 'core/theme.dart';
import 'presentation/home_shell.dart';

class HabitosApp extends StatelessWidget {
  const HabitosApp({super.key, required this.controller});
  final HabitController controller;

  @override
  Widget build(BuildContext context) {
    return HabitScope(
      controller: controller,
      child: MaterialApp(
        title: 'Hábitos',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        themeMode: ThemeMode.system,
        home: const HomeShell(),
      ),
    );
  }
}

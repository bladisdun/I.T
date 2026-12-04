import 'package:flutter_test/flutter_test.dart';
import 'package:habitos/app.dart';
import 'package:habitos/application/habit_controller.dart';
import 'package:habitos/data/memory_habit_repository.dart';
import 'package:habitos/domain/habit.dart';
import 'package:habitos/domain/measure_type.dart';

void main() {
  testWidgets('estado vacío y navegación entre vistas', (tester) async {
    final c = HabitController(MemoryHabitRepository());
    await c.load();
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(HabitosApp(controller: c));
    await tester.pumpAndSettle();

    expect(find.text('Aún no tienes hábitos'), findsOneWidget);
    await tester.tap(find.text('Tabla'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Cuando crees hábitos'), findsOneWidget);
    await tester.tap(find.text('Calendario'));
    await tester.pumpAndSettle();
    expect(find.text('Calendario'), findsWidgets);
    semantics.dispose();
  });

  testWidgets('Sí/No: un toque marca hecho, otro "no lo hice", otro limpia', (
    tester,
  ) async {
    final c = HabitController(MemoryHabitRepository());
    await c.load();
    await c.saveHabit(
      Habit(name: 'Meditar', type: MeasureType.check, startDate: c.today),
    );
    await tester.pumpWidget(HabitosApp(controller: c));
    final toggle = find.bySemanticsLabel(RegExp('^Meditar, '));

    expect(
      find.bySemanticsLabel('0 de 1 hábitos cumplidos hoy'),
      findsOneWidget,
    );
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel('1 de 1 hábitos cumplidos hoy'),
      findsOneWidget,
    );

    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel('0 de 1 hábitos cumplidos hoy'),
      findsOneWidget,
    );
    expect(find.text('No lo hice'), findsOneWidget); // subtítulo de la fila

    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(find.text('No lo hice'), findsNothing);
  });

  testWidgets(
    'otros tipos: botón "No lo hice", píldora para deshacer y se oculta al registrar',
    (tester) async {
      final c = HabitController(MemoryHabitRepository());
      await c.load();
      await c.saveHabit(
        Habit(name: 'Agua', type: MeasureType.count, startDate: c.today),
      );
      await c.saveHabit(
        Habit(
          name: 'Redes',
          type: MeasureType.duration,
          goal: 45,
          goalMode: GoalMode.atMost,
          startDate: c.today,
        ),
      );
      await tester.pumpWidget(HabitosApp(controller: c));

      // Agua admite la marca; Redes (límite máximo) no.
      expect(find.bySemanticsLabel('Marcar que no hice Agua'), findsOneWidget);
      expect(find.bySemanticsLabel('Marcar que no hice Redes'), findsNothing);

      await tester.tap(find.bySemanticsLabel('Marcar que no hice Agua'));
      await tester.pumpAndSettle();
      final undo = find.bySemanticsLabel('Quitar la marca de no hecho de Agua');
      expect(undo, findsOneWidget);
      expect(find.text('No lo hice'), findsWidgets);

      await tester.tap(undo);
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Marcar que no hice Agua'), findsOneWidget);

      // Al registrar algo, el botón deja de ofrecerse.
      await tester.tap(find.bySemanticsLabel('Sumar uno a Agua'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Marcar que no hice Agua'), findsNothing);
    },
  );
}

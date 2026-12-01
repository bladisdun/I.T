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
    await tester.pumpWidget(HabitosApp(controller: c));

    expect(find.text('Aún no tienes hábitos'), findsOneWidget);
    await tester.tap(find.text('Tabla'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Cuando crees hábitos'), findsOneWidget);
    await tester.tap(find.text('Calendario'));
    await tester.pumpAndSettle();
    expect(find.text('Calendario'), findsWidgets);
  });

  testWidgets('marcar un hábito sí/no desde Hoy actualiza el avance', (
    tester,
  ) async {
    final c = HabitController(MemoryHabitRepository());
    await c.load();
    await c.saveHabit(
      Habit(name: 'Meditar', type: MeasureType.check, startDate: c.today),
    );
    await tester.pumpWidget(HabitosApp(controller: c));

    expect(find.textContaining('0 de 1 cumplidos'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Meditar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('1 de 1 cumplidos'), findsOneWidget);
  });
}

import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:habitos/app.dart';
import 'package:habitos/application/habit_controller.dart';
import 'package:habitos/data/memory_habit_repository.dart';
import 'package:habitos/dev/demo_data.dart';

Future<HabitController> demo() async {
  final c = HabitController(MemoryHabitRepository());
  await c.load();
  await seedDemoData(c);
  return c;
}

Future<void> openTab(WidgetTester t, String label) async {
  await t.tap(find.bySemanticsLabel(label).last);
  await t.pumpAndSettle();
}

void main() {
  for (final tab in ['Hoy', 'Tabla', 'Calendario']) {
    testWidgets('$tab: zonas táctiles de 48 dp y controles con nombre', (
      t,
    ) async {
      final handle = t.ensureSemantics();
      await t.binding.setSurfaceSize(const Size(390, 844));
      await t.pumpWidget(HabitosApp(controller: await demo()));
      await t.pumpAndSettle();
      await openTab(t, tab);
      await expectLater(t, meetsGuideline(androidTapTargetGuideline));
      await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
      await t.binding.setSurfaceSize(null);
    });

    testWidgets('$tab: sin desbordes con texto al 200 %', (t) async {
      await t.binding.setSurfaceSize(const Size(360, 740));
      t.platformDispatcher.textScaleFactorTestValue = 2.0;
      await t.pumpWidget(HabitosApp(controller: await demo()));
      await t.pumpAndSettle();
      await openTab(t, tab);
      expect(t.takeException(), isNull);
      t.platformDispatcher.clearAllTestValues();
      await t.binding.setSurfaceSize(null);
    });
  }
}

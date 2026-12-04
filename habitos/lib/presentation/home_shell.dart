import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'calendar/calendar_screen.dart';
import 'form/habit_form_screen.dart';
import 'table/table_screen.dart';
import 'today/today_screen.dart';
import 'widgets/common.dart';
import 'widgets/floating_nav.dart';
import 'widgets/pressable.dart';
import '../core/theme.dart';

/// Ancho a partir del cual se usa riel lateral (clase de ventana "medium" de Material 3).
const _railBreakpoint = 600.0;

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  // La clave conserva el estado de las pestañas al cambiar entre barra y riel (rotación).
  final _bodyKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final body = IndexedStack(
      key: _bodyKey,
      index: _index,
      children: const [TodayScreen(), TableScreen(), CalendarScreen()],
    );
    void add() => openHabitForm(context);

    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth >= _railBreakpoint) {
          return Scaffold(
            body: Row(
              children: [
                SafeArea(
                  child: NavigationRail(
                    selectedIndex: _index,
                    onDestinationSelected: (i) => setState(() => _index = i),
                    labelType: NavigationRailLabelType.all,
                    leading: Padding(
                      padding: const EdgeInsets.only(bottom: Space.md),
                      child: Pressable(
                        label: 'Nuevo hábito',
                        onTap: add,
                        child: Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: t.ink,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(LucideIcons.plus, color: t.onInk),
                        ),
                      ),
                    ),
                    destinations: [
                      for (final d in mainDestinations)
                        NavigationRailDestination(
                          icon: Icon(d.icon),
                          label: Text(d.label),
                        ),
                    ],
                  ),
                ),
                Expanded(child: ContentWidth(child: body)),
              ],
            ),
          );
        }
        return Scaffold(
          body: Stack(
            children: [
              Positioned.fill(child: body),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: SafeArea(
                  top: false,
                  child: FloatingNav(
                    index: _index,
                    onSelect: (i) => setState(() => _index = i),
                    onAdd: add,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

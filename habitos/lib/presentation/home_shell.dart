import 'package:material_ui/material_ui.dart';

import 'calendar/calendar_screen.dart';
import 'table/table_screen.dart';
import 'today/today_screen.dart';
import 'widgets/common.dart';

/// Ancho a partir del cual se usa riel lateral (clase de ventana "medium" de Material 3).
const _railBreakpoint = 600.0;

const _destinations = [
  (
    icon: Icons.check_circle_outline,
    selected: Icons.check_circle,
    label: 'Hoy',
  ),
  (
    icon: Icons.grid_view_outlined,
    selected: Icons.grid_view_rounded,
    label: 'Tabla',
  ),
  (
    icon: Icons.calendar_month_outlined,
    selected: Icons.calendar_month,
    label: 'Calendario',
  ),
];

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
    final divider = Theme.of(context).dividerTheme.color!;
    final body = IndexedStack(
      key: _bodyKey,
      index: _index,
      children: const [TodayScreen(), TableScreen(), CalendarScreen()],
    );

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
                    leading: const SizedBox(height: 12),
                    destinations: [
                      for (final d in _destinations)
                        NavigationRailDestination(
                          icon: Icon(d.icon),
                          selectedIcon: Icon(d.selected),
                          label: Text(d.label),
                        ),
                    ],
                  ),
                ),
                VerticalDivider(width: 1, color: divider),
                Expanded(child: ContentWidth(child: body)),
              ],
            ),
          );
        }
        return Scaffold(
          body: body,
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: divider)),
            ),
            child: NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: [
                for (final d in _destinations)
                  NavigationDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.selected),
                    label: d.label,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

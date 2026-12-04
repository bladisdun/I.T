import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import 'pressable.dart';

/// Pide un número. Devuelve null si se cancela.
Future<double?> askNumber(
  BuildContext context, {
  required String title,
  String unit = '',
  String action = 'Registrar',
  List<double> quick = const [],
  double? initial,
}) {
  return showModalBottomSheet<double>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _NumberSheet(
      title: title,
      unit: unit,
      action: action,
      quick: quick,
      initial: initial,
    ),
  );
}

class _NumberSheet extends StatefulWidget {
  const _NumberSheet({
    required this.title,
    required this.unit,
    required this.action,
    required this.quick,
    this.initial,
  });
  final String title, unit, action;
  final List<double> quick;
  final double? initial;

  @override
  State<_NumberSheet> createState() => _NumberSheetState();
}

class _NumberSheetState extends State<_NumberSheet> {
  late final _ctrl = TextEditingController(
    text: widget.initial == null ? '' : _fmt(widget.initial!),
  );

  static String _fmt(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  double? get _value => double.tryParse(_ctrl.text.trim().replaceAll(',', '.'));

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final valid = (_value ?? 0) > 0;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.title,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontSize: 17),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _ctrl,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
              decoration: InputDecoration(
                hintText: '0',
                suffixText: widget.unit,
                suffixStyle: TextStyle(
                  color: context.tokens.muted,
                  fontSize: 15,
                ),
              ),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => valid ? Navigator.pop(context, _value) : null,
            ),
            if (widget.quick.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  for (final q in widget.quick)
                    ActionChip(
                      label: Text('+${_fmt(q)}'),
                      backgroundColor: context.tokens.subtle,
                      side: BorderSide.none,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      onPressed: () =>
                          setState(() => _ctrl.text = _fmt((_value ?? 0) + q)),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: valid ? () => Navigator.pop(context, _value) : null,
              child: Text(widget.action),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pide una nota de 1 a 5 con botones grandes. Devuelve null si se cancela.
Future<int?> askRating(
  BuildContext context, {
  required String title,
  int? current,
}) {
  return showModalBottomSheet<int>(
    context: context,
    builder: (_) => SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontSize: 17),
            ),
            const SizedBox(height: 4),
            Text(
              '1 es lo más bajo y 5 lo más alto.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var i = 1; i <= 5; i++)
                  Pressable(
                    minSize: 56,
                    haptic: true,
                    selected: current == i,
                    label: 'Valoración $i de 5',
                    onTap: () => Navigator.pop(context, i),
                    child: Container(
                      width: 56,
                      height: 56,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: current == i
                            ? context.tokens.ink
                            : context.tokens.subtle,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        '$i',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: current == i
                              ? context.tokens.onInk
                              : context.tokens.ink,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

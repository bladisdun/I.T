/// Las formas de medir un hábito.
enum MeasureType {
  check('Sí / No', 'Lo hice o no lo hice.'),
  count('Veces', 'Cuántas veces lo hice en el día.'),
  quantity('Cantidad', 'Una medida con unidad: km, páginas, litros…'),
  duration('Tiempo haciendo', 'Minutos dedicados, con cronómetro.'),
  abstain(
    'Tiempo sin hacerlo',
    'Cuánto llevo sin caer en algo que quiero dejar.',
  ),
  rating('Valoración', 'Una nota del 1 al 5: ánimo, calidad del sueño…'),
  timeOfDay('Hora', 'A qué hora ocurre: despertar, acostarme…');

  const MeasureType(this.label, this.description);
  final String label;
  final String description;

  /// Los registros del día se suman.
  bool get accumulates => this == count || this == quantity || this == duration;
}

/// Si la meta es un mínimo o un límite.
enum GoalMode {
  atLeast('Al menos'),
  atMost('Como máximo');

  const GoalMode(this.label);
  final String label;
}

/// Periodo sobre el que se evalúa la meta.
enum GoalPeriod {
  day('Por día'),
  week('Por semana'),
  month('Por mes');

  const GoalPeriod(this.label);
  final String label;
}

import 'habit.dart';

/// Contrato de almacenamiento. La app usa SQLite; los tests, memoria.
abstract interface class HabitRepository {
  Future<List<Habit>> habits();
  Future<List<Entry>> entries();

  /// Inserta si no tiene id; actualiza si lo tiene. Devuelve el guardado.
  Future<Habit> saveHabit(Habit habit);
  Future<void> deleteHabit(int id);

  Future<Entry> saveEntry(Entry entry);
  Future<void> deleteEntry(int id);

  /// Ajustes sencillos clave-valor (por ejemplo, los recordatorios).
  Future<Map<String, String>> settings();
  Future<void> saveSetting(String key, String value);

  /// Sustituye todo (restaurar copia de seguridad).
  Future<void> replaceAll(List<Habit> habits, List<Entry> entries);
}

import '../domain/habit.dart';
import '../domain/habit_repository.dart';

/// Repositorio en memoria: para tests y para la vista previa web.
class MemoryHabitRepository implements HabitRepository {
  final _habits = <int, Habit>{};
  final _entries = <int, Entry>{};
  final _settings = <String, String>{};
  int _next = 1;

  @override
  Future<List<Habit>> habits() async => _habits.values.toList();

  @override
  Future<List<Entry>> entries() async => _entries.values.toList();

  @override
  Future<Habit> saveHabit(Habit habit) async {
    final saved = habit.id == null ? habit.copyWith(id: _next++) : habit;
    _habits[saved.id!] = saved;
    return saved;
  }

  @override
  Future<void> deleteHabit(int id) async {
    _habits.remove(id);
    _entries.removeWhere((_, e) => e.habitId == id);
  }

  @override
  Future<Entry> saveEntry(Entry entry) async {
    final saved = entry.id == null ? entry.copyWith(id: _next++) : entry;
    _entries[saved.id!] = saved;
    return saved;
  }

  @override
  Future<void> deleteEntry(int id) async => _entries.remove(id);

  @override
  Future<Map<String, String>> settings() async => Map.of(_settings);

  @override
  Future<void> saveSetting(String key, String value) async =>
      _settings[key] = value;

  @override
  Future<void> replaceAll(List<Habit> habits, List<Entry> entries) async {
    _habits
      ..clear()
      ..addEntries(habits.map((h) => MapEntry(h.id!, h)));
    _entries
      ..clear()
      ..addEntries(entries.map((e) => MapEntry(e.id!, e)));
    _next =
        [..._habits.keys, ..._entries.keys, 0].reduce((a, b) => a > b ? a : b) +
        1;
  }
}

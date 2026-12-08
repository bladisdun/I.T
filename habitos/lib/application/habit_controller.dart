import 'package:flutter/foundation.dart';

import '../core/dates.dart';
import '../data/backup_codec.dart';
import '../domain/habit.dart';
import '../domain/habit_log.dart';
import '../domain/habit_repository.dart';
import '../domain/measure_type.dart';
import '../domain/reminder_settings.dart';

/// Estado de la app. Todo cabe en memoria (es un uso personal), así que cada
/// cambio se guarda en el repositorio y se recalculan los [HabitLog].
class HabitController extends ChangeNotifier {
  HabitController(this._repo, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final HabitRepository _repo;
  final DateTime Function() _clock;

  List<Habit> _habits = [];
  Map<int, HabitLog> _logs = {};
  List<Entry> _entries = [];
  ReminderSettings _reminders = const ReminderSettings();

  DateTime get now => _clock();
  DateTime get today => dateOnly(now);
  List<Habit> get habits => _habits;
  ReminderSettings get reminders => _reminders;
  bool get isEmpty => _habits.isEmpty;

  HabitLog logOf(Habit h) => _logs[h.id] ?? HabitLog(h, const [], today: today);

  Habit? habitById(int id) {
    for (final h in _habits) {
      if (h.id == id) return h;
    }
    return null;
  }

  Future<void> load() async {
    _habits = await _repo.habits();
    _entries = await _repo.entries();
    _reminders = _parseReminders(await _repo.settings());
    _reindex();
  }

  void _reindex() {
    _habits.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    final byHabit = <int, List<Entry>>{};
    for (final e in _entries) {
      byHabit.putIfAbsent(e.habitId, () => []).add(e);
    }
    _logs = {
      for (final h in _habits)
        h.id!: HabitLog(h, byHabit[h.id] ?? const [], today: today),
    };
    notifyListeners();
  }

  // ---- Hábitos ---------------------------------------------------------

  Future<void> saveHabit(Habit habit) async {
    final toSave = habit.id == null
        ? habit.copyWith(sortOrder: _habits.length)
        : habit;
    final saved = await _repo.saveHabit(toSave);
    _habits = [..._habits.where((h) => h.id != saved.id), saved];
    _reindex();
  }

  Future<void> deleteHabit(Habit habit) async {
    await _repo.deleteHabit(habit.id!);
    _habits = _habits.where((h) => h.id != habit.id).toList();
    _entries = _entries.where((e) => e.habitId != habit.id).toList();
    _reindex();
  }

  // ---- Registros -------------------------------------------------------

  /// Momento con el que se guarda un registro del [day]: ahora si es hoy,
  /// mediodía si es otro día (así nunca cae en el día equivocado).
  DateTime _stamp(DateTime day) =>
      sameDay(day, today) ? now : DateTime(day.year, day.month, day.day, 12);

  Future<void> _add(
    Habit h,
    DateTime day,
    double value, {
    String note = '',
  }) async {
    // Registrar algo ese día anula una marca previa de "no lo hice".
    await _removeWhere(
      (e) => e.habitId == h.id && e.missed && sameDay(e.at, day),
    );
    final saved = await _repo.saveEntry(
      Entry(habitId: h.id!, at: _stamp(day), value: value, note: note),
    );
    _entries = [..._entries, saved];
  }

  Future<void> _removeWhere(bool Function(Entry) test) async {
    for (final e in _entries.where(test)) {
      await _repo.deleteEntry(e.id!);
    }
    _entries = _entries.where((e) => !test(e)).toList();
  }

  /// Suma un registro (veces, cantidad, tiempo).
  Future<void> add(
    Habit h,
    DateTime day,
    double value, {
    String note = '',
  }) async {
    await _add(h, day, value, note: note);
    _reindex();
  }

  /// Sí/No: marca o desmarca el día.
  Future<void> toggleCheck(Habit h, DateTime day) async {
    final key = dateOnly(day);
    if (logOf(h).loggedOn(key)) {
      await _removeWhere((e) => e.habitId == h.id && sameDay(e.at, key));
    } else {
      await _add(h, key, 1);
    }
    _reindex();
  }

  /// Marca el día como "no lo hice". Quita lo que hubiera registrado ese día.
  Future<void> markMissed(Habit h, DateTime day) async {
    if (!logOf(h).canMarkMissed) return;
    await _removeWhere((e) => e.habitId == h.id && sameDay(e.at, day));
    final saved = await _repo.saveEntry(
      Entry(habitId: h.id!, at: _stamp(day), value: 0, missed: true),
    );
    _entries = [..._entries, saved];
    _reindex();
  }

  /// Quita la marca de "no lo hice" de ese día.
  Future<void> clearMissed(Habit h, DateTime day) async {
    await _removeWhere(
      (e) => e.habitId == h.id && e.missed && sameDay(e.at, day),
    );
    _reindex();
  }

  /// Sí/No con tres estados: pendiente → hecho → no lo hice → pendiente.
  Future<void> cycleCheck(Habit h, DateTime day) async {
    final log = logOf(h);
    if (log.missedOn(day)) {
      await clearMissed(h, day);
    } else if (log.loggedOn(day)) {
      await markMissed(h, day);
    } else {
      await toggleCheck(h, day);
    }
  }

  /// Valoración y hora: un único valor por día (reemplaza el anterior).
  Future<void> setSingle(Habit h, DateTime day, double value) async {
    await _removeWhere((e) => e.habitId == h.id && sameDay(e.at, day));
    await _add(h, day, value);
    _reindex();
  }

  Future<void> removeEntry(Entry e) async {
    await _repo.deleteEntry(e.id!);
    _entries = _entries.where((x) => x.id != e.id).toList();
    _reindex();
  }

  /// Vuelve a guardar un registro eliminado (deshacer).
  Future<void> restoreEntry(Entry e) async {
    final saved = await _repo.saveEntry(
      Entry(habitId: e.habitId, at: e.at, value: e.value, note: e.note),
    );
    _entries = [..._entries, saved];
    _reindex();
  }

  /// Quita el último registro del día (deshacer un "+1").
  Future<void> removeLastOn(Habit h, DateTime day) async {
    final es = logOf(h).entriesOn(day);
    if (es.isNotEmpty) await removeEntry(es.first);
  }

  // ---- Cronómetro y recaídas -------------------------------------------

  Future<void> startTimer(Habit h) => saveHabit(h.copyWith(timerStart: now));

  /// Detiene el cronómetro y registra los minutos transcurridos.
  Future<void> stopTimer(Habit h) async {
    final start = h.timerStart;
    if (start == null) return;
    final minutes = now.difference(start).inSeconds / 60;
    await _repo.saveHabit(h.copyWith(clearTimer: true));
    _habits = [
      for (final x in _habits) x.id == h.id ? h.copyWith(clearTimer: true) : x,
    ];
    if (minutes >= 0.1) {
      await _add(h, today, double.parse(minutes.toStringAsFixed(1)));
    }
    _reindex();
  }

  Future<void> cancelTimer(Habit h) => saveHabit(h.copyWith(clearTimer: true));

  /// "Tiempo sin hacerlo": registra una recaída y reinicia el contador.
  Future<void> relapse(Habit h) => add(h, today, 1);

  // ---- Recordatorios ---------------------------------------------------

  static ReminderSettings _parseReminders(Map<String, String> s) =>
      ReminderSettings(
        reviewEnabled: s['review_enabled'] == '1',
        reviewMinutes:
            int.tryParse(s['review_minutes'] ?? '') ??
            ReminderSettings.defaultReviewMinutes,
      );

  Future<void> saveReminders(ReminderSettings r) async {
    await _repo.saveSetting('review_enabled', r.reviewEnabled ? '1' : '0');
    await _repo.saveSetting('review_minutes', '${r.reviewMinutes}');
    _reminders = r;
    notifyListeners();
  }

  // ---- Copia de seguridad ----------------------------------------------

  String exportBackup() => BackupCodec.encode(_habits, _entries);

  Future<void> importBackup(String source) async {
    final data = BackupCodec.decode(source);
    await _repo.replaceAll(data.habits, data.entries);
    await load();
  }

  /// Hábitos de un tipo concreto (útil para vistas filtradas).
  Iterable<Habit> ofType(MeasureType t) => _habits.where((h) => h.type == t);
}

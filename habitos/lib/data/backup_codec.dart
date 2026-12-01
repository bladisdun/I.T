import 'dart:convert';

import '../domain/habit.dart';
import 'mappers.dart';

/// Copia de seguridad en JSON legible: se puede guardar en cualquier lugar.
class BackupCodec {
  static const _version = 1;

  static String encode(List<Habit> habits, List<Entry> entries) =>
      const JsonEncoder.withIndent(' ').convert({
        'app': 'habitos',
        'version': _version,
        'habits': habits.map((h) => h.toMap()).toList(),
        'entries': entries.map((e) => e.toMap()).toList(),
      });

  /// Lanza [FormatException] si el texto no es una copia válida.
  static ({List<Habit> habits, List<Entry> entries}) decode(String source) {
    try {
      final json = jsonDecode(source) as Map<String, dynamic>;
      if (json['app'] != 'habitos') {
        throw const FormatException('No es una copia de Hábitos.');
      }
      return (
        habits: [
          for (final m in json['habits'] as List)
            HabitMap.fromMap(Map<String, Object?>.from(m as Map)),
        ],
        entries: [
          for (final m in json['entries'] as List)
            EntryMap.fromMap(Map<String, Object?>.from(m as Map)),
        ],
      );
    } on FormatException {
      rethrow;
    } catch (_) {
      throw const FormatException(
        'El texto no es una copia de seguridad válida.',
      );
    }
  }
}

/// Ajustes globales de recordatorios.
class ReminderSettings {
  const ReminderSettings({
    this.reviewEnabled = false,
    this.reviewMinutes = defaultReviewMinutes,
  });

  /// Aviso diario para repasar y registrar los hábitos.
  final bool reviewEnabled;

  /// Hora del repaso, en minutos desde medianoche.
  final int reviewMinutes;

  /// 21:00
  static const defaultReviewMinutes = 21 * 60;

  ReminderSettings copyWith({bool? reviewEnabled, int? reviewMinutes}) =>
      ReminderSettings(
        reviewEnabled: reviewEnabled ?? this.reviewEnabled,
        reviewMinutes: reviewMinutes ?? this.reviewMinutes,
      );

  @override
  bool operator ==(Object other) =>
      other is ReminderSettings &&
      other.reviewEnabled == reviewEnabled &&
      other.reviewMinutes == reviewMinutes;

  @override
  int get hashCode => Object.hash(reviewEnabled, reviewMinutes);
}

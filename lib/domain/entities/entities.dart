import 'package:freezed_annotation/freezed_annotation.dart';

part 'entities.freezed.dart';

enum Priority {
  low('Basse'),
  medium('Moyenne'),
  high('Haute');

  const Priority(this.label);
  final String label;
}

enum GoalStatus {
  active('En cours'),
  paused('En pause'),
  done('Terminé'),
  archived('Archivé');

  const GoalStatus(this.label);
  final String label;
}

enum HabitType {
  binary('Oui / non'),
  quantity('Quantité'),
  duration('Durée'),
  frequency('Fréquence');

  const HabitType(this.label);
  final String label;
}

enum FrequencyType {
  daily('Tous les jours'),
  weekdays('Certains jours'),
  timesPerWeek('X fois par semaine'),
  timesPerMonth('X fois par mois'),
  everyNDays('Tous les N jours');

  const FrequencyType(this.label);
  final String label;
}

enum HabitStatus {
  active('Active'),
  paused('En pause'),
  archived('Archivée');

  const HabitStatus(this.label);
  final String label;
}

enum LogStatus {
  completed('Réalisée'),
  partial('Partielle'),
  missed('Manquée'),
  postponed('Reportée'),
  rest('Repos');

  const LogStatus(this.label);
  final String label;
}

@freezed
class Goal with _$Goal {
  const factory Goal({
    required String id,
    required String title,
    @Default('') String description,
    required String category,
    @Default('') String motivation,
    @Default(Priority.medium) Priority priority,
    @Default(GoalStatus.active) GoalStatus status,
    required DateTime createdAt,
    required DateTime startDate,
    DateTime? deadline,
    @Default(100) double target,
    @Default('%') String unit,
    @Default(0) double current,
  }) = _Goal;
}

@freezed
class Habit with _$Habit {
  const factory Habit({
    required String id,
    String? goalId,
    required String name,
    @Default('') String description,
    required String category,
    @Default(0) int icon,
    @Default(0xFF16A36A) int color,
    @Default(HabitType.binary) HabitType type,
    @Default(FrequencyType.daily) FrequencyType frequency,

    /// Bit 0 = lundi ... bit 6 = dimanche.
    @Default(127) int weekdays,

    /// Nombre de fois (semaine, mois) ou intervalle en jours.
    @Default(1) int frequencyValue,
    @Default('') String trigger,
    @Default('') String obstacle,
    @Default('') String obstaclePlan,
    @Default('') String minimalTarget,
    @Default('') String idealTarget,
    @Default(HabitStatus.active) HabitStatus status,
    required DateTime createdAt,
  }) = _Habit;
}

@freezed
class HabitLog with _$HabitLog {
  const factory HabitLog({
    required String habitId,

    /// Jour local sans heure.
    required DateTime day,
    required LogStatus status,
  }) = _HabitLog;
}

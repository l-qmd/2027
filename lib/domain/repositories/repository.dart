import '../entities/entities.dart';

abstract interface class Repository {
  Stream<List<Goal>> watchGoals();
  Stream<List<Habit>> watchHabits();
  Stream<List<HabitLog>> watchLogs();

  Future<void> saveGoal(Goal goal);
  Future<void> deleteGoal(String id);
  Future<void> saveHabit(Habit habit);
  Future<void> deleteHabit(String id);

  /// Un seul statut par habitude et par jour ; null efface la saisie.
  Future<void> setLog(String habitId, DateTime day, LogStatus? status);
}

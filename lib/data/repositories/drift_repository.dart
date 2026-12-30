import 'package:drift/drift.dart';

import '../../core/database/database.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/repository.dart';
import '../../domain/usecases/rules.dart';

class DriftRepository implements Repository {
  DriftRepository(this.db);

  final AppDatabase db;

  @override
  Stream<List<Goal>> watchGoals() =>
      (db.select(db.goals)..orderBy([(t) => OrderingTerm(expression: t.createdAt)]))
          .watch()
          .map((rows) => [
                for (final r in rows)
                  Goal(
                    id: r.id,
                    title: r.title,
                    description: r.description,
                    category: r.category,
                    motivation: r.motivation,
                    priority: r.priority,
                    status: r.status,
                    createdAt: r.createdAt,
                    startDate: r.startDate,
                    deadline: r.deadline,
                    target: r.target,
                    unit: r.unit,
                    current: r.current,
                  ),
              ]);

  @override
  Stream<List<Habit>> watchHabits() =>
      (db.select(db.habits)..orderBy([(t) => OrderingTerm(expression: t.createdAt)]))
          .watch()
          .map((rows) => [
                for (final r in rows)
                  Habit(
                    id: r.id,
                    goalId: r.goalId,
                    name: r.name,
                    description: r.description,
                    category: r.category,
                    icon: r.icon,
                    color: r.color,
                    type: r.type,
                    frequency: r.frequency,
                    weekdays: r.weekdays,
                    frequencyValue: r.frequencyValue,
                    trigger: r.trigger,
                    obstacle: r.obstacle,
                    obstaclePlan: r.obstaclePlan,
                    minimalTarget: r.minimalTarget,
                    idealTarget: r.idealTarget,
                    status: r.status,
                    createdAt: r.createdAt,
                  ),
              ]);

  @override
  Stream<List<HabitLog>> watchLogs() =>
      db.select(db.habitLogs).watch().map((rows) => [
            for (final r in rows)
              HabitLog(
                habitId: r.habitId,
                day: DateTime.parse(r.day),
                status: r.status,
              ),
          ]);

  // insertOnConflictUpdate met à jour sans supprimer la ligne, ce qui évite
  // de déclencher les suppressions en cascade.
  @override
  Future<void> saveGoal(Goal g) => db.into(db.goals).insertOnConflictUpdate(
        GoalsCompanion.insert(
          id: g.id,
          title: g.title,
          description: g.description,
          category: g.category,
          motivation: g.motivation,
          priority: g.priority,
          status: g.status,
          createdAt: g.createdAt,
          updatedAt: DateTime.now(),
          startDate: g.startDate,
          deadline: Value(g.deadline),
          target: g.target,
          unit: g.unit,
          current: g.current,
        ),
      );

  @override
  Future<void> saveHabit(Habit h) => db.into(db.habits).insertOnConflictUpdate(
        HabitsCompanion.insert(
          id: h.id,
          goalId: Value(h.goalId),
          name: h.name,
          description: h.description,
          category: h.category,
          icon: h.icon,
          color: h.color,
          type: h.type,
          frequency: h.frequency,
          weekdays: h.weekdays,
          frequencyValue: h.frequencyValue,
          trigger: h.trigger,
          obstacle: h.obstacle,
          obstaclePlan: h.obstaclePlan,
          minimalTarget: h.minimalTarget,
          idealTarget: h.idealTarget,
          status: h.status,
          createdAt: h.createdAt,
          updatedAt: DateTime.now(),
        ),
      );

  @override
  Future<void> deleteGoal(String id) =>
      (db.delete(db.goals)..where((t) => t.id.equals(id))).go();

  @override
  Future<void> deleteHabit(String id) =>
      (db.delete(db.habits)..where((t) => t.id.equals(id))).go();

  @override
  Future<void> setLog(String habitId, DateTime day, LogStatus? status) async {
    final key = dayKey(day);
    if (status == null) {
      await (db.delete(db.habitLogs)
            ..where((t) => t.habitId.equals(habitId) & t.day.equals(key)))
          .go();
      return;
    }
    await db.into(db.habitLogs).insertOnConflictUpdate(
          HabitLogsCompanion.insert(
            habitId: habitId,
            day: key,
            status: status,
            updatedAt: DateTime.now(),
          ),
        );
  }
}

import 'dart:io';

import 'package:become_better/core/database/database.dart';
import 'package:become_better/data/repositories/drift_repository.dart';
import 'package:become_better/domain/entities/entities.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

final now = DateTime(2027, 1, 4);

Goal goal() => Goal(
    id: 'g', title: 'Lire plus', category: 'Études', createdAt: now, startDate: now);

Habit habit() => Habit(
    id: 'h', goalId: 'g', name: 'Lire', category: 'Études', createdAt: now);

void main() {
  late AppDatabase db;
  late DriftRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = DriftRepository(db);
  });
  tearDown(() => db.close());

  test('création et modification d’un objectif', () async {
    await repo.saveGoal(goal());
    await repo.saveGoal(goal().copyWith(title: 'Lire davantage'));
    final goals = await repo.watchGoals().first;
    expect(goals.single.title, 'Lire davantage');
  });

  test('une seule validation par jour, modifiable', () async {
    await repo.saveGoal(goal());
    await repo.saveHabit(habit());
    await repo.setLog('h', now, LogStatus.partial);
    await repo.setLog('h', now, LogStatus.completed);
    final logs = await repo.watchLogs().first;
    expect(logs.single.status, LogStatus.completed);
  });

  test('modifier une habitude conserve son historique', () async {
    await repo.saveGoal(goal());
    await repo.saveHabit(habit());
    await repo.setLog('h', now, LogStatus.completed);
    await repo.saveHabit(habit().copyWith(name: 'Lire le soir'));
    expect(await repo.watchLogs().first, hasLength(1));
  });

  test('supprimer un objectif conserve les habitudes', () async {
    await repo.saveGoal(goal());
    await repo.saveHabit(habit());
    await repo.deleteGoal('g');
    final habits = await repo.watchHabits().first;
    expect(habits.single.goalId, isNull);
  });

  test('les données persistent après réouverture', () async {
    final dir = await Directory.systemTemp.createTemp('bb');
    final file = File('${dir.path}/db.sqlite');
    final first = AppDatabase(NativeDatabase(file));
    await DriftRepository(first).saveGoal(goal());
    await first.close();
    final second = AppDatabase(NativeDatabase(file));
    expect(await DriftRepository(second).watchGoals().first, hasLength(1));
    await second.close();
    await dir.delete(recursive: true);
  });
}

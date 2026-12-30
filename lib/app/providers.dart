import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/database/database.dart';
import '../data/repositories/drift_repository.dart';
import '../domain/entities/entities.dart';
import '../domain/repositories/repository.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final repositoryProvider = Provider<Repository>(
    (ref) => DriftRepository(ref.watch(databaseProvider)));

final goalsProvider = StreamProvider<List<Goal>>(
    (ref) => ref.watch(repositoryProvider).watchGoals());

final habitsProvider = StreamProvider<List<Habit>>(
    (ref) => ref.watch(repositoryProvider).watchHabits());

final logsProvider = StreamProvider<List<HabitLog>>(
    (ref) => ref.watch(repositoryProvider).watchLogs());

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../domain/entities/entities.dart';

part 'database.g.dart';

@DataClassName('GoalRow')
class Goals extends Table {
  TextColumn get id => text()();
  TextColumn get title => text().withLength(min: 1, max: 120)();
  TextColumn get description => text()();
  TextColumn get category => text()();
  TextColumn get motivation => text()();
  TextColumn get priority => textEnum<Priority>()();
  TextColumn get status => textEnum<GoalStatus>()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get deadline => dateTime().nullable()();
  RealColumn get target => real()();
  TextColumn get unit => text()();
  RealColumn get current => real()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('HabitRow')
class Habits extends Table {
  TextColumn get id => text()();
  TextColumn get goalId =>
      text().nullable().references(Goals, #id, onDelete: KeyAction.setNull)();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  TextColumn get description => text()();
  TextColumn get category => text()();
  IntColumn get icon => integer()();
  IntColumn get color => integer()();
  TextColumn get type => textEnum<HabitType>()();
  TextColumn get frequency => textEnum<FrequencyType>()();
  IntColumn get weekdays => integer()();
  IntColumn get frequencyValue => integer()();
  TextColumn get trigger => text()();
  TextColumn get obstacle => text()();
  TextColumn get obstaclePlan => text()();
  TextColumn get minimalTarget => text()();
  TextColumn get idealTarget => text()();
  TextColumn get status => textEnum<HabitStatus>()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('HabitLogRow')
class HabitLogs extends Table {
  TextColumn get habitId =>
      text().references(Habits, #id, onDelete: KeyAction.cascade)();

  /// Format AAAA-MM-JJ : insensible aux changements d'heure.
  TextColumn get day => text()();
  TextColumn get status => textEnum<LogStatus>()();
  DateTimeColumn get updatedAt => dateTime()();

  /// La clé primaire empêche les doublons.
  @override
  Set<Column> get primaryKey => {habitId, day};
}

@DriftDatabase(tables: [Goals, Habits, HabitLogs])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'become_better'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
      );
}

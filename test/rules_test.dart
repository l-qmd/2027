import 'package:become_better/domain/entities/entities.dart';
import 'package:become_better/domain/usecases/rules.dart';
import 'package:flutter_test/flutter_test.dart';

Habit habit({
  FrequencyType frequency = FrequencyType.daily,
  int weekdays = 127,
  int value = 1,
}) =>
    Habit(
      id: 'h',
      name: 'Lire',
      category: 'Études',
      frequency: frequency,
      weekdays: weekdays,
      frequencyValue: value,
      createdAt: DateTime(2027, 1, 4), // lundi
    );

HabitLog log(int day, LogStatus status) =>
    HabitLog(habitId: 'h', day: DateTime(2027, 1, day), status: status);

void main() {
  test('jours choisis uniquement', () {
    final h = habit(frequency: FrequencyType.weekdays, weekdays: 1);
    expect(isScheduled(h, DateTime(2027, 1, 11), []), isTrue);
    expect(isScheduled(h, DateTime(2027, 1, 12), []), isFalse);
  });

  test('rien avant la création', () {
    expect(isScheduled(habit(), DateTime(2027, 1, 3), []), isFalse);
  });

  test('quota hebdomadaire', () {
    final h = habit(frequency: FrequencyType.timesPerWeek, value: 2);
    final logs = [log(4, LogStatus.completed), log(5, LogStatus.partial)];
    expect(isScheduled(h, DateTime(2027, 1, 6), logs), isFalse);
    expect(isScheduled(h, DateTime(2027, 1, 11), logs), isTrue);
  });

  test('repos et reports ne sont pas des échecs', () {
    final s = computeStats(
      [
        log(4, LogStatus.completed),
        log(5, LogStatus.rest),
        log(6, LogStatus.postponed),
        log(7, LogStatus.missed),
      ],
      DateTime(2027, 1, 4),
      DateTime(2027, 1, 10),
    );
    expect(s.completionRate, 0.5);
    expect(s.activeDays, 1);
  });

  test('aucune donnée : aucun taux inventé', () {
    expect(const Stats().completionRate, isNull);
  });

  test('reprise proposée après trois jours sans réalisation', () {
    expect(needsGentleRestart(habit(), DateTime(2027, 1, 8), []), isTrue);
    expect(
      needsGentleRestart(
          habit(), DateTime(2027, 1, 8), [log(6, LogStatus.partial)]),
      isFalse,
    );
  });
}

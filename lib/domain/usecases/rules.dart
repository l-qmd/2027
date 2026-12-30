import '../entities/entities.dart';

/// Règles de calcul pures (aucune dépendance Flutter ni base de données).

DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

DateTime weekStart(DateTime d) => addDays(d, 1 - d.weekday);

int _daysBetween(DateTime a, DateTime b) => DateTime.utc(b.year, b.month, b.day)
    .difference(DateTime.utc(a.year, a.month, a.day))
    .inDays;

bool _isDone(LogStatus s) =>
    s == LogStatus.completed || s == LogStatus.partial;

/// Indique si l'habitude est prévue le jour donné.
///
/// Pour les fréquences « X fois », elle reste proposée tant que le quota
/// de la période n'était pas atteint avant ce jour.
bool isScheduled(Habit h, DateTime day, Iterable<HabitLog> logs) {
  final d = dayOf(day);
  final created = dayOf(h.createdAt);
  if (d.isBefore(created)) return false;

  bool quotaOpen(DateTime from) {
    final done = logs
        .where((l) =>
            l.habitId == h.id &&
            _isDone(l.status) &&
            !l.day.isBefore(from) &&
            l.day.isBefore(d))
        .length;
    return done < h.frequencyValue;
  }

  return switch (h.frequency) {
    FrequencyType.daily => true,
    FrequencyType.weekdays => h.weekdays & (1 << (d.weekday - 1)) != 0,
    FrequencyType.timesPerWeek => quotaOpen(weekStart(d)),
    FrequencyType.timesPerMonth => quotaOpen(DateTime(d.year, d.month)),
    FrequencyType.everyNDays =>
      _daysBetween(created, d) % (h.frequencyValue < 1 ? 1 : h.frequencyValue) ==
          0,
  };
}

class Stats {
  const Stats({
    this.completed = 0,
    this.partial = 0,
    this.missed = 0,
    this.activeDays = 0,
  });

  final int completed;
  final int partial;
  final int missed;
  final int activeDays;

  /// Réalisations complètes / (complètes + partielles + manquées).
  /// Repos, reports et jours sans saisie sont exclus.
  /// null s'il n'y a rien à mesurer : on n'invente pas de 0 %.
  double? get completionRate {
    final total = completed + partial + missed;
    return total == 0 ? null : completed / total;
  }
}

Stats computeStats(Iterable<HabitLog> logs, DateTime from, DateTime to) {
  var completed = 0, partial = 0, missed = 0;
  final days = <String>{};
  for (final l in logs) {
    if (l.day.isBefore(dayOf(from)) || l.day.isAfter(dayOf(to))) continue;
    if (l.status == LogStatus.completed) completed++;
    if (l.status == LogStatus.partial) partial++;
    if (l.status == LogStatus.missed) missed++;
    if (_isDone(l.status)) days.add(dayKey(l.day));
  }
  return Stats(
    completed: completed,
    partial: partial,
    missed: missed,
    activeDays: days.length,
  );
}

/// Vrai si les 3 derniers jours prévus (hors repos) n'ont aucune réalisation.
bool needsGentleRestart(Habit h, DateTime today, Iterable<HabitLog> logs) {
  final mine = {
    for (final l in logs)
      if (l.habitId == h.id) dayKey(l.day): l.status,
  };
  var found = 0;
  for (var i = 1; i <= 60 && found < 3; i++) {
    final d = addDays(dayOf(today), -i);
    final status = mine[dayKey(d)];
    if (status != null && _isDone(status)) return false;
    if (status == LogStatus.rest || !isScheduled(h, d, logs)) continue;
    found++;
  }
  return found == 3;
}

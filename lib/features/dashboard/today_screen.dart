import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/providers.dart';
import '../../core/widgets/common.dart';
import '../../domain/entities/entities.dart';
import '../../domain/usecases/rules.dart';

class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  /// null = aujourd'hui (reste juste après minuit).
  DateTime? _picked;

  @override
  Widget build(BuildContext context) {
    final habitsValue = ref.watch(habitsProvider);
    final logsValue = ref.watch(logsProvider);
    final goals = ref.watch(goalsProvider).valueOrNull ?? const <Goal>[];
    final error = habitsValue.error ?? logsValue.error;
    if (error != null) {
      return Center(child: Text('Lecture des données impossible : $error'));
    }
    if (!habitsValue.hasValue || !logsValue.hasValue) {
      return const Center(child: CircularProgressIndicator());
    }

    final logs = logsValue.requireValue;
    final today = dayOf(DateTime.now());
    final day = _picked ?? today;
    final byHabit = {
      for (final l in logs)
        if (dayKey(l.day) == dayKey(day)) l.habitId: l.status,
    };
    // Une saisie existante reste visible même si l'habitude a changé depuis.
    final planned = habitsValue.requireValue
        .where((h) =>
            byHabit.containsKey(h.id) ||
            (h.status == HabitStatus.active && isScheduled(h, day, logs)))
        .toList();
    final done =
        planned.where((h) => byHabit[h.id] == LogStatus.completed).length;
    final partial =
        planned.where((h) => byHabit[h.id] == LogStatus.partial).length;
    final excused = planned
        .where((h) =>
            byHabit[h.id] == LogStatus.rest ||
            byHabit[h.id] == LogStatus.postponed)
        .length;
    final expected = planned.length - excused;
    final week = computeStats(logs, weekStart(today), today);
    final priorities = goals
        .where((g) => g.status == GoalStatus.active)
        .toList()
      ..sort((a, b) => b.priority.index.compareTo(a.priority.index));

    void move(int n) {
      final next = addDays(day, n);
      setState(() => _picked = next == today ? null : next);
    }

    final title = Theme.of(context).textTheme.titleMedium;

    return Scaffold(
      appBar: AppBar(
        title: Text(day == today ? "Aujourd'hui" : 'Journée passée'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/habit/new'),
        icon: const Icon(Icons.add),
        label: const Text('Habitude'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
        children: [
          Row(children: [
            IconButton(
                tooltip: 'Jour précédent',
                onPressed: () => move(-1),
                icon: const Icon(Icons.chevron_left)),
            Expanded(
              child: Text(
                DateFormat('EEEE d MMMM', 'fr').format(day),
                textAlign: TextAlign.center,
              ),
            ),
            IconButton(
                tooltip: 'Jour suivant',
                onPressed: day.isBefore(today) ? () => move(1) : null,
                icon: const Icon(Icons.chevron_right)),
          ]),
          Text(
            DateTime.now().hour < 18
                ? 'Bonjour, un petit pas à la fois.'
                : 'Bonsoir, chaque action compte.',
            style: title,
          ),
          const SizedBox(height: 12),
          if (planned.isEmpty)
            const EmptyState(
              icon: Icons.spa_outlined,
              message:
                  'Rien de prévu ce jour-là.\nAjoute une habitude, même toute petite.',
            )
          else ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$done réalisée(s) sur $expected', style: title),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                        value: expected == 0 ? 0 : done / expected),
                    const SizedBox(height: 8),
                    Text(
                        '$partial partielle(s) · ${expected - done - partial} restante(s)'),
                  ],
                ),
              ),
            ),
            for (final h in planned)
              _HabitTile(
                habit: h,
                status: byHabit[h.id],
                gentle: day == today &&
                    !byHabit.containsKey(h.id) &&
                    needsGentleRestart(h, today, logs),
                onStatus: (s) async {
                  HapticFeedback.selectionClick();
                  await ref.read(repositoryProvider).setLog(h.id, day, s);
                },
              ),
          ],
          if (priorities.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text('Objectifs prioritaires', style: title),
            for (final g in priorities.take(3))
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(g.title),
                subtitle: LinearProgressIndicator(
                    value: g.target <= 0
                        ? 0
                        : (g.current / g.target).clamp(0.0, 1.0)),
                onTap: () => context.push('/goal/${g.id}'),
              ),
          ],
          if (week.completed + week.partial > 0) ...[
            const SizedBox(height: 12),
            Text('Cette semaine', style: title),
            Text(
                '${week.completed} réalisation(s), ${week.partial} partielle(s), ${week.activeDays} jour(s) actif(s).'),
          ],
        ],
      ),
    );
  }
}

class _HabitTile extends StatelessWidget {
  const _HabitTile({
    required this.habit,
    required this.status,
    required this.gentle,
    required this.onStatus,
  });

  final Habit habit;
  final LogStatus? status;
  final bool gentle;
  final ValueChanged<LogStatus?> onStatus;

  @override
  Widget build(BuildContext context) {
    final details = [
      status?.label ?? 'À faire',
      if (habit.idealTarget.isNotEmpty) 'Idéal : ${habit.idealTarget}',
      if (habit.minimalTarget.isNotEmpty) 'Minimum : ${habit.minimalTarget}',
      if (gentle) 'Tu peux reprendre doucement. Même une petite action compte.',
    ];
    final done = status == LogStatus.completed;

    return Card(
      child: ListTile(
        leading: Icon(habitIcons[habit.icon % habitIcons.length],
            color: Color(habit.color)),
        title: Text(habit.name),
        subtitle: Text(details.join('\n')),
        onTap: () => context.push('/habit/${habit.id}'),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          IconButton(
            tooltip: done ? 'Annuler' : 'Valider',
            onPressed: () => onStatus(done ? null : LogStatus.completed),
            icon: Icon(done ? Icons.check_circle : Icons.circle_outlined,
                color: Theme.of(context).colorScheme.primary),
          ),
          PopupMenuButton<String>(
            tooltip: 'Autres statuts',
            onSelected: (v) => onStatus(
                v == 'clear' ? null : LogStatus.values.byName(v)),
            itemBuilder: (_) => [
              for (final s in LogStatus.values)
                PopupMenuItem(value: s.name, child: Text(s.label)),
              const PopupMenuItem(
                  value: 'clear', child: Text('Effacer la saisie')),
            ],
          ),
        ]),
      ),
    );
  }
}

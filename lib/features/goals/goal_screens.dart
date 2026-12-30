import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../app/providers.dart';
import '../../core/widgets/common.dart';
import '../../domain/entities/entities.dart';

String _number(double v) =>
    v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();

double _ratio(Goal g) =>
    g.target <= 0 ? 0 : (g.current / g.target).clamp(0.0, 1.0);

class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goals = ref.watch(goalsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Objectifs')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/goal/new'),
        icon: const Icon(Icons.add),
        label: const Text('Objectif'),
      ),
      body: goals.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur : $e')),
        data: (list) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            if (list.isEmpty)
              const EmptyState(
                  icon: Icons.flag_outlined,
                  message: 'Quel premier progrès veux-tu accomplir ?'),
            for (final g in list)
              Card(
                child: ListTile(
                  title: Text(g.title),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          '${g.category} · ${g.status.label} · priorité ${g.priority.label.toLowerCase()}'),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(value: _ratio(g)),
                    ],
                  ),
                  onTap: () => context.push('/goal/${g.id}'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class GoalDetail extends ConsumerWidget {
  const GoalDetail({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goal = ref
        .watch(goalsProvider)
        .valueOrNull
        ?.where((g) => g.id == id)
        .firstOrNull;
    if (goal == null) {
      return Scaffold(
          appBar: AppBar(), body: const Center(child: Text('Chargement…')));
    }
    final habits = (ref.watch(habitsProvider).valueOrNull ?? const <Habit>[])
        .where((h) => h.goalId == id)
        .toList();
    final names = {for (final h in habits) h.id: h.name};
    final history = (ref.watch(logsProvider).valueOrNull ?? const <HabitLog>[])
        .where((l) => names.containsKey(l.habitId))
        .toList()
      ..sort((a, b) => b.day.compareTo(a.day));
    final date = DateFormat('d MMM yyyy', 'fr');
    final title = Theme.of(context).textTheme.titleMedium;

    return Scaffold(
      appBar: AppBar(
        title: Text(goal.title),
        actions: [
          IconButton(
              tooltip: 'Modifier',
              onPressed: () => context.push('/goal/$id/edit'),
              icon: const Icon(Icons.edit_outlined)),
          IconButton(
              tooltip: 'Supprimer',
              onPressed: () async {
                if (!await confirmDelete(context, 'cet objectif')) return;
                await ref.read(repositoryProvider).deleteGoal(id);
                if (context.mounted) context.pop();
              },
              icon: const Icon(Icons.delete_outline)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (goal.description.isNotEmpty) Text(goal.description),
          if (goal.motivation.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('Pourquoi c’est important', style: title),
            Text(goal.motivation),
          ],
          const SizedBox(height: 16),
          LinearProgressIndicator(value: _ratio(goal)),
          Text(
              '${_number(goal.current)} / ${_number(goal.target)} ${goal.unit}'),
          Text('Début : ${date.format(goal.startDate)}'),
          if (goal.deadline != null)
            Text('Échéance : ${date.format(goal.deadline!)}'),
          const SizedBox(height: 16),
          Choice<GoalStatus>(
            key: ValueKey(goal.status),
            label: 'Statut',
            value: goal.status,
            items: {for (final s in GoalStatus.values) s: s.label},
            onChanged: (s) => ref
                .read(repositoryProvider)
                .saveGoal(goal.copyWith(status: s)),
          ),
          Text('Habitudes associées', style: title),
          for (final h in habits)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(h.name),
              subtitle: Text(h.status.label),
              onTap: () => context.push('/habit/${h.id}'),
            ),
          TextButton.icon(
              onPressed: () => context.push('/habit/new?goal=$id'),
              icon: const Icon(Icons.add),
              label: const Text('Ajouter une habitude')),
          if (history.isNotEmpty) Text('Historique récent', style: title),
          for (final l in history.take(20))
            Text(
                '${date.format(l.day)} · ${names[l.habitId]} · ${l.status.label}'),
        ],
      ),
    );
  }
}

class GoalForm extends ConsumerStatefulWidget {
  const GoalForm({super.key, this.id});

  final String? id;

  @override
  ConsumerState<GoalForm> createState() => _GoalFormState();
}

class _GoalFormState extends ConsumerState<GoalForm> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _category = TextEditingController(text: categories.first);
  final _motivation = TextEditingController();
  final _target = TextEditingController(text: '100');
  final _current = TextEditingController(text: '0');
  final _unit = TextEditingController(text: '%');
  Goal? _existing;
  Priority _priority = Priority.medium;
  DateTime _start = DateTime.now();
  DateTime? _deadline;

  @override
  void initState() {
    super.initState();
    final g = ref
        .read(goalsProvider)
        .valueOrNull
        ?.where((g) => g.id == widget.id)
        .firstOrNull;
    if (g == null) return;
    _existing = g;
    _title.text = g.title;
    _description.text = g.description;
    _category.text = g.category;
    _motivation.text = g.motivation;
    _target.text = _number(g.target);
    _current.text = _number(g.current);
    _unit.text = g.unit;
    _priority = g.priority;
    _start = g.startDate;
    _deadline = g.deadline;
  }

  @override
  void dispose() {
    for (final c in [
      _title,
      _description,
      _category,
      _motivation,
      _target,
      _current,
      _unit
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<DateTime?> _pick(DateTime initial) => showDatePicker(
        context: context,
        initialDate: initial,
        firstDate: DateTime(2000),
        lastDate: DateTime(2100),
      );

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    if (_deadline != null && _deadline!.isBefore(_start)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text("L'échéance doit suivre la date de début.")));
      return;
    }
    double parse(TextEditingController c) =>
        double.parse(c.text.trim().replaceAll(',', '.'));
    final category = _category.text.trim();
    await ref.read(repositoryProvider).saveGoal(Goal(
          id: _existing?.id ?? const Uuid().v4(),
          title: _title.text.trim(),
          description: _description.text.trim(),
          category: category.isEmpty ? 'Autre' : category,
          motivation: _motivation.text.trim(),
          priority: _priority,
          status: _existing?.status ?? GoalStatus.active,
          createdAt: _existing?.createdAt ?? DateTime.now(),
          startDate: _start,
          deadline: _deadline,
          target: parse(_target),
          current: parse(_current),
          unit: _unit.text.trim(),
        ));
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final date = DateFormat('d MMM yyyy', 'fr');
    return Scaffold(
      appBar: AppBar(
          title: Text(
              widget.id == null ? 'Nouvel objectif' : "Modifier l'objectif")),
      body: Form(
        key: _form,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            Field(_title, 'Titre', required: true),
            Field(_description, 'Description', lines: 3),
            Field(_motivation, 'Pourquoi cet objectif ?', lines: 2),
            Field(_category, 'Catégorie (libre)'),
            Wrap(spacing: 8, children: [
              for (final c in categories)
                ActionChip(
                    label: Text(c), onPressed: () => _category.text = c),
            ]),
            const SizedBox(height: 12),
            Choice<Priority>(
              label: 'Priorité',
              value: _priority,
              items: {for (final p in Priority.values) p: p.label},
              onChanged: (p) => setState(() => _priority = p),
            ),
            Field(_target, 'Résultat cible', number: true),
            Field(_current, 'Progression actuelle', number: true),
            Field(_unit, 'Unité (facultative)'),
            ListTile(
              title: Text('Début : ${date.format(_start)}'),
              onTap: () async {
                final d = await _pick(_start);
                if (d != null) setState(() => _start = d);
              },
            ),
            ListTile(
              title: Text(_deadline == null
                  ? 'Ajouter une échéance'
                  : 'Échéance : ${date.format(_deadline!)}'),
              onTap: () async {
                final d = await _pick(_deadline ?? _start);
                if (d != null) setState(() => _deadline = d);
              },
              trailing: _deadline == null
                  ? null
                  : IconButton(
                      tooltip: "Retirer l'échéance",
                      onPressed: () => setState(() => _deadline = null),
                      icon: const Icon(Icons.close)),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: _save, child: const Text('Enregistrer')),
          ]),
        ),
      ),
    );
  }
}

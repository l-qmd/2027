import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../app/providers.dart';
import '../../core/widgets/common.dart';
import '../../domain/entities/entities.dart';

class HabitForm extends ConsumerStatefulWidget {
  const HabitForm({super.key, this.id, this.goalId});

  final String? id;
  final String? goalId;

  @override
  ConsumerState<HabitForm> createState() => _HabitFormState();
}

class _HabitFormState extends ConsumerState<HabitForm> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _category = TextEditingController(text: categories.first);
  final _trigger = TextEditingController();
  final _obstacle = TextEditingController();
  final _plan = TextEditingController();
  final _minimal = TextEditingController();
  final _ideal = TextEditingController();
  final _value = TextEditingController(text: '3');
  Habit? _existing;
  String? _goalId;
  int _icon = 0;
  int _color = habitColors.first;
  int _weekdays = 127;
  HabitType _type = HabitType.binary;
  FrequencyType _frequency = FrequencyType.daily;
  HabitStatus _status = HabitStatus.active;

  @override
  void initState() {
    super.initState();
    _goalId = widget.goalId;
    final h = ref
        .read(habitsProvider)
        .valueOrNull
        ?.where((h) => h.id == widget.id)
        .firstOrNull;
    if (h == null) return;
    _existing = h;
    _goalId = h.goalId;
    _name.text = h.name;
    _description.text = h.description;
    _category.text = h.category;
    _trigger.text = h.trigger;
    _obstacle.text = h.obstacle;
    _plan.text = h.obstaclePlan;
    _minimal.text = h.minimalTarget;
    _ideal.text = h.idealTarget;
    _value.text = '${h.frequencyValue}';
    _icon = h.icon;
    _color = h.color;
    _weekdays = h.weekdays;
    _type = h.type;
    _frequency = h.frequency;
    _status = h.status;
  }

  @override
  void dispose() {
    for (final c in [
      _name,
      _description,
      _category,
      _trigger,
      _obstacle,
      _plan,
      _minimal,
      _ideal,
      _value
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _needsValue =>
      _frequency != FrequencyType.daily &&
      _frequency != FrequencyType.weekdays;

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final value = _needsValue ? int.tryParse(_value.text.trim()) : 1;
    final max = switch (_frequency) {
      FrequencyType.timesPerWeek => 7,
      FrequencyType.timesPerMonth => 28,
      _ => 365,
    };
    String? problem;
    if (value == null || value < 1 || value > max) {
      problem = 'Indique un nombre entier entre 1 et $max.';
    } else if (_frequency == FrequencyType.weekdays && _weekdays == 0) {
      problem = 'Choisis au moins un jour.';
    }
    if (problem != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(problem)));
      return;
    }
    final category = _category.text.trim();
    await ref.read(repositoryProvider).saveHabit(Habit(
          id: _existing?.id ?? const Uuid().v4(),
          goalId: _goalId,
          name: _name.text.trim(),
          description: _description.text.trim(),
          category: category.isEmpty ? 'Autre' : category,
          icon: _icon,
          color: _color,
          type: _type,
          frequency: _frequency,
          weekdays: _weekdays,
          frequencyValue: value!,
          trigger: _trigger.text.trim(),
          obstacle: _obstacle.text.trim(),
          obstaclePlan: _plan.text.trim(),
          minimalTarget: _minimal.text.trim(),
          idealTarget: _ideal.text.trim(),
          status: _status,
          createdAt: _existing?.createdAt ?? DateTime.now(),
        ));
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final goals = ref.watch(goalsProvider).valueOrNull ?? const <Goal>[];
    const dayNames = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];

    return Scaffold(
      appBar: AppBar(
        title: Text(
            widget.id == null ? 'Nouvelle habitude' : "Détail de l'habitude"),
        actions: [
          if (widget.id != null)
            IconButton(
              tooltip: 'Supprimer',
              onPressed: () async {
                if (!await confirmDelete(
                    context, 'cette habitude et son historique')) {
                  return;
                }
                await ref.read(repositoryProvider).deleteHabit(widget.id!);
                if (context.mounted) context.pop();
              },
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: Form(
        key: _form,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            Field(_name, 'Nom', required: true),
            Field(_description, 'Description', lines: 2),
            Field(_category, 'Catégorie (libre)'),
            Choice<String?>(
              label: 'Objectif associé',
              value: goals.any((g) => g.id == _goalId) ? _goalId : null,
              items: {null: 'Aucun', for (final g in goals) g.id: g.title},
              onChanged: (v) => setState(() => _goalId = v),
            ),
            Choice<HabitType>(
              label: 'Type',
              value: _type,
              items: {for (final t in HabitType.values) t: t.label},
              onChanged: (v) => setState(() => _type = v),
            ),
            Field(_ideal, 'Objectif idéal (ex. 20 pages)'),
            Field(_minimal, 'Objectif minimal (ex. 2 pages)'),
            Choice<FrequencyType>(
              label: 'Fréquence',
              value: _frequency,
              items: {for (final f in FrequencyType.values) f: f.label},
              onChanged: (v) => setState(() => _frequency = v),
            ),
            if (_needsValue)
              Field(_value, 'Nombre (fois ou intervalle)', number: true),
            if (_frequency == FrequencyType.weekdays)
              Wrap(spacing: 4, children: [
                for (var i = 0; i < 7; i++)
                  FilterChip(
                    label: Text(dayNames[i]),
                    selected: _weekdays & (1 << i) != 0,
                    onSelected: (_) => setState(() => _weekdays ^= 1 << i),
                  ),
              ]),
            const SizedBox(height: 12),
            Field(_trigger, 'Lorsque [situation], je vais [action]', lines: 2),
            Field(_obstacle, 'Obstacle probable'),
            Field(_plan, 'Si cet obstacle arrive, alors je…', lines: 2),
            Wrap(children: [
              for (var i = 0; i < habitIcons.length; i++)
                IconButton(
                  tooltip: 'Icône ${i + 1}',
                  isSelected: _icon == i,
                  onPressed: () => setState(() => _icon = i),
                  icon: Icon(habitIcons[i],
                      color: _icon == i ? Color(_color) : null),
                ),
            ]),
            Wrap(children: [
              for (final c in habitColors)
                IconButton(
                  tooltip: 'Couleur',
                  onPressed: () => setState(() => _color = c),
                  icon: Icon(_color == c ? Icons.check_circle : Icons.circle,
                      color: Color(c)),
                ),
            ]),
            const SizedBox(height: 12),
            Choice<HabitStatus>(
              label: 'Statut',
              value: _status,
              items: {for (final s in HabitStatus.values) s: s.label},
              onChanged: (v) => setState(() => _status = v),
            ),
            FilledButton(onPressed: _save, child: const Text('Enregistrer')),
          ]),
        ),
      ),
    );
  }
}

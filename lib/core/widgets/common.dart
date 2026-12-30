import 'package:flutter/material.dart';

const habitIcons = [
  Icons.check_circle_outline,
  Icons.menu_book_outlined,
  Icons.fitness_center,
  Icons.water_drop_outlined,
  Icons.self_improvement,
  Icons.work_outline,
  Icons.directions_run,
  Icons.savings_outlined,
];

const habitColors = [
  0xFF16A36A,
  0xFF3B82F6,
  0xFF8B5CF6,
  0xFFD97706,
  0xFF0891B2,
];

const categories = [
  'Santé',
  'Sport',
  'Études',
  'Travail',
  'Productivité',
  'Développement personnel',
  'Relations',
  'Finances',
  'Autre',
];

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
        child: Column(children: [
          Icon(icon, size: 48, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 16),
          Text(message, textAlign: TextAlign.center),
        ]),
      );
}

class Field extends StatelessWidget {
  const Field(this.controller, this.label,
      {super.key, this.required = false, this.number = false, this.lines = 1});

  final TextEditingController controller;
  final String label;
  final bool required;
  final bool number;
  final int lines;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          controller: controller,
          maxLines: lines,
          maxLength: required ? 120 : null,
          keyboardType: number
              ? const TextInputType.numberWithOptions(decimal: true)
              : null,
          decoration: InputDecoration(labelText: label),
          validator: (v) {
            final value = (v ?? '').trim();
            if (required && value.isEmpty) return 'Champ obligatoire';
            if (number) {
              final n = double.tryParse(value.replaceAll(',', '.'));
              if (n == null || !n.isFinite || n < 0) {
                return 'Nombre positif attendu';
              }
            }
            return null;
          },
        ),
      );
}

class Choice<T> extends StatelessWidget {
  const Choice({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final T value;
  final Map<T, String> items;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: DropdownButtonFormField<T>(
          value: value,
          isExpanded: true,
          decoration: InputDecoration(labelText: label),
          items: [
            for (final e in items.entries)
              DropdownMenuItem(value: e.key, child: Text(e.value)),
          ],
          onChanged: (v) => onChanged(v as T),
        ),
      );
}

Future<bool> confirmDelete(BuildContext context, String what) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Supprimer $what ?'),
        content: const Text('Cette action est définitive.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Annuler')),
          FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Supprimer')),
        ],
      ),
    ) ??
    false;

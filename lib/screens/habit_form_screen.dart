import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/habit.dart';
import '../models/habit_category.dart';
import '../providers/habit_provider.dart';
import '../utils/date_utils.dart';
import '../utils/validators.dart';

/// Used for both adding ([habit] is null) and editing a habit.
class HabitFormScreen extends StatefulWidget {
  const HabitFormScreen({super.key, this.habit});

  final Habit? habit;

  @override
  State<HabitFormScreen> createState() => _HabitFormScreenState();
}

class _HabitFormScreenState extends State<HabitFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.habit?.name);
  late final _description =
      TextEditingController(text: widget.habit?.description);
  late HabitCategory? _category = widget.habit?.category;
  late int? _reminder = widget.habit?.reminderMinutes;
  bool _saving = false;
  bool _submitted = false;

  bool get _isEditing => widget.habit != null;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final initial = _reminder ?? 9 * 60;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initial ~/ 60, minute: initial % 60),
    );
    if (time != null && mounted) {
      setState(() => _reminder = time.hour * 60 + time.minute);
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    // After the first try, errors update while the user types.
    setState(() => _submitted = true);
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final provider = context.read<HabitProvider>();
    if (_isEditing) {
      await provider.update(widget.habit!.copyWith(
        name: _name.text.trim(),
        description: _description.text.trim(),
        category: _category,
        reminderMinutes: () => _reminder,
      ));
    } else {
      await provider.add(Habit(
        name: _name.text.trim(),
        description: _description.text.trim(),
        category: _category!,
        reminderMinutes: _reminder,
        createdAt: DateTime.now(),
      ));
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit habit' : 'New habit')),
      body: Form(
        key: _formKey,
        autovalidateMode: _submitted
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              maxLength: 40,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Habit name'),
              validator: validateHabitName,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _description,
              maxLength: 150,
              maxLines: 3,
              decoration:
                  const InputDecoration(labelText: 'Description (optional)'),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<HabitCategory>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Category'),
              items: [
                for (final c in HabitCategory.values)
                  DropdownMenuItem(value: c, child: Text(c.label)),
              ],
              onChanged: (value) => setState(() => _category = value),
              validator: (value) =>
                  value == null ? 'Please choose a category' : null,
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.alarm),
                title: const Text('Reminder'),
                subtitle: Text(_reminder == null
                    ? 'No reminder'
                    : formatMinutes(_reminder!)),
                onTap: _pickTime,
                trailing: _reminder == null
                    ? const Icon(Icons.chevron_right)
                    : IconButton(
                        tooltip: 'Remove reminder',
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() => _reminder = null),
                      ),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.check),
              label: Text(_isEditing ? 'Save changes' : 'Create habit'),
            ),
          ],
        ),
      ),
    );
  }
}

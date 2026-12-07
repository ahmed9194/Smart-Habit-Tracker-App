String? validateHabitName(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return 'Please enter a habit name';
  if (text.length < 3) return 'Name must be at least 3 characters';
  return null;
}

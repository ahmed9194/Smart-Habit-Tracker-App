import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/settings_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Settings',
            style: theme.textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        TextFormField(
          initialValue: settings.userName,
          maxLength: 20,
          decoration: const InputDecoration(
            labelText: 'Your name',
            prefixIcon: Icon(Icons.person),
          ),
          onChanged: settings.setUserName,
        ),
        const SizedBox(height: 8),
        Text('Theme', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        SegmentedButton<ThemeMode>(
          segments: const [
            ButtonSegment(value: ThemeMode.system, label: Text('System')),
            ButtonSegment(value: ThemeMode.light, label: Text('Light')),
            ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
          ],
          selected: {settings.themeMode},
          onSelectionChanged: (s) => settings.setThemeMode(s.first),
        ),
        const SizedBox(height: 16),
        Text('Color', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final e in SettingsProvider.themeColors.entries)
              ChoiceChip(
                avatar: CircleAvatar(backgroundColor: e.value),
                showCheckmark: false,
                label: Text(e.key),
                selected: settings.colorName == e.key,
                onSelected: (_) => settings.setColorName(e.key),
              ),
          ],
        ),
        const SizedBox(height: 16),
        SwitchListTile(
          title: const Text('Show daily quote'),
          value: settings.showQuote,
          onChanged: settings.setShowQuote,
        ),
        SwitchListTile(
          title: const Text('In-app reminders'),
          subtitle: const Text('Shown on the home screen while the app is open'),
          value: settings.remindersEnabled,
          onChanged: settings.setRemindersEnabled,
        ),
      ],
    );
  }
}

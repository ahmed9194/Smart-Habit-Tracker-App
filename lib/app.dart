import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/habit_repository.dart';
import 'providers/habit_provider.dart';
import 'providers/quote_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/home_shell.dart';
import 'services/quote_service.dart';

class HabitApp extends StatelessWidget {
  const HabitApp({
    super.key,
    required this.repository,
    required this.prefs,
    required this.quoteService,
  });

  final HabitRepository repository;
  final SharedPreferences prefs;
  final QuoteService quoteService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
            create: (_) => HabitProvider(repository)..load()),
        ChangeNotifierProvider(create: (_) => SettingsProvider(prefs)),
        ChangeNotifierProvider(
            create: (_) => QuoteProvider(quoteService)..load()),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) => MaterialApp(
          title: 'Smart Habit Tracker',
          debugShowCheckedModeBanner: false,
          theme: _theme(settings.seedColor, Brightness.light),
          darkTheme: _theme(settings.seedColor, Brightness.dark),
          themeMode: settings.themeMode,
          home: const HomeShell(),
        ),
      ),
    );
  }

  ThemeData _theme(Color seed, Brightness brightness) {
    final scheme =
        ColorScheme.fromSeed(seedColor: seed, brightness: brightness);
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}

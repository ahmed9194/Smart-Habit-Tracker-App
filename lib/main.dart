import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/sqlite_habit_repository.dart';
import 'services/quote_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = await SqliteHabitRepository.open();
  final prefs = await SharedPreferences.getInstance();
  runApp(HabitApp(
    repository: repository,
    prefs: prefs,
    quoteService: QuoteService(),
  ));
}

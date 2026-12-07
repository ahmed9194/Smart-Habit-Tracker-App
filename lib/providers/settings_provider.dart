import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App settings, saved with SharedPreferences.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._prefs);

  final SharedPreferences _prefs;

  static const themeColors = <String, Color>{
    'Indigo': Color(0xFF4F46E5),
    'Emerald': Color(0xFF059669),
    'Orange': Color(0xFFEA580C),
    'Pink': Color(0xFFDB2777),
  };

  ThemeMode get themeMode => ThemeMode.values.firstWhere(
        (m) => m.name == _prefs.getString('themeMode'),
        orElse: () => ThemeMode.system,
      );

  String get colorName {
    final name = _prefs.getString('themeColor');
    return themeColors.containsKey(name) ? name! : 'Indigo';
  }

  Color get seedColor => themeColors[colorName]!;
  String get userName => _prefs.getString('userName') ?? '';
  bool get showQuote => _prefs.getBool('showQuote') ?? true;
  bool get remindersEnabled => _prefs.getBool('reminders') ?? true;

  Future<void> setThemeMode(ThemeMode mode) =>
      _save(_prefs.setString('themeMode', mode.name));
  Future<void> setColorName(String name) =>
      _save(_prefs.setString('themeColor', name));
  Future<void> setUserName(String name) =>
      _save(_prefs.setString('userName', name.trim()));
  Future<void> setShowQuote(bool value) =>
      _save(_prefs.setBool('showQuote', value));
  Future<void> setRemindersEnabled(bool value) =>
      _save(_prefs.setBool('reminders', value));

  Future<void> _save(Future<bool> write) async {
    await write;
    notifyListeners();
  }
}

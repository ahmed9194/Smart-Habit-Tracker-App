# Smart Habit Tracker

Flutter course project (team of 5).

## Run it (Android phone or emulator)

Needs Flutter 3.35 or newer. Open a terminal inside this folder:

```bash
flutter create --platforms=android .   # adds the android/ folder, keeps the code
flutter pub get
flutter test
flutter run
```

Use Android (or iOS). SQLite through `sqflite` does not run on Chrome or Windows.

Before building a release APK, add this line to
`android/app/src/main/AndroidManifest.xml`, above `<application>`,
so the quote API works:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

Then: `flutter build apk --release`

## Features

- Add, edit, delete habits; ListView; Done / Not done
- Form validation, navigation, Provider state management
- SQLite (habits and history), SharedPreferences (settings)
- REST API quote (dummyjson.com) parsed into a Dart model, offline fallback
- Search, status and category filters, progress %, weekly stats, two charts,
  in-app reminders (while the app is open), light/dark themes and 4 colors

## Structure

    lib/
      models/     Habit, HabitCategory, Quote
      data/       repository interface, SQLite and in-memory versions
      services/   quote API
      providers/  habits, settings, quote (state)
      screens/    habits, form, details, statistics, settings
      widgets/    cards, tiles, charts
      utils/      dates, validation
    test/         unit tests

## Team

| Name | ID |
|------|----|
| [Member 1] | [ID] |
| [Member 2] | [ID] |
| [Member 3] | [ID] |
| [Member 4] | [ID] |
| [Member 5] | [ID] |

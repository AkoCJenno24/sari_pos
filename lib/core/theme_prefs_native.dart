import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

Future<File> _prefFile(String name) async {
  final dir = await getApplicationSupportDirectory();
  return File(p.join(dir.path, name));
}

Future<bool?> loadDarkModePreference() async {
  if (Platform.environment.containsKey('FLUTTER_TEST')) return null;
  try {
    final file = await _prefFile('sari_pos_theme_mode.txt');
    if (!await file.exists()) return null;
    final raw = (await file.readAsString()).trim();
    if (raw == 'dark') return true;
    if (raw == 'light') return false;
    return null;
  } catch (_) {
    return null;
  }
}

Future<void> saveDarkModePreference(bool darkMode) async {
  if (Platform.environment.containsKey('FLUTTER_TEST')) return;
  try {
    final file = await _prefFile('sari_pos_theme_mode.txt');
    await file.writeAsString(darkMode ? 'dark' : 'light');
  } catch (_) {
    // Ignore preference write failures; app remains usable offline.
  }
}

Future<bool?> loadFilipinoPreference() async {
  if (Platform.environment.containsKey('FLUTTER_TEST')) return null;
  try {
    final file = await _prefFile('sari_pos_language.txt');
    if (!await file.exists()) return null;
    final raw = (await file.readAsString()).trim();
    if (raw == 'fil') return true;
    if (raw == 'en') return false;
    return null;
  } catch (_) {
    return null;
  }
}

Future<void> saveFilipinoPreference(bool filipino) async {
  if (Platform.environment.containsKey('FLUTTER_TEST')) return;
  try {
    final file = await _prefFile('sari_pos_language.txt');
    await file.writeAsString(filipino ? 'fil' : 'en');
  } catch (_) {
    // Ignore preference write failures; app remains usable offline.
  }
}

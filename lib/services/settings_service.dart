import 'package:hive_flutter/hive_flutter.dart';
import '../models/settings.dart';

class SettingsService {
  static const String _boxName = 'settingsBox';
  static const String _settingsKey = 'appSettings';

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(SettingsAdapter());
    await Hive.openBox<Settings>(_boxName);
  }

  static Settings getSettings() {
    final box = Hive.box<Settings>(_boxName);
    return box.get(_settingsKey) ?? Settings.defaultSettings();
  }

  static Future<void> saveSettings(Settings settings) async {
    final box = Hive.box<Settings>(_boxName);
    await box.put(_settingsKey, settings);
  }
}

import 'dart:async';
import 'dart:convert';

import 'package:adhan/adhan.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';
import 'notification_sync.dart';

class SettingsStore extends ChangeNotifier {
  SettingsStore(this._prefs);

  final SharedPreferences _prefs;
  static const _key = 'app_settings_v1';

  AppSettings _settings = AppSettings.defaults();
  AppSettings get settings => _settings;

  Future<void> load() async {
    final raw = _prefs.getString(_key);
    if (raw != null) {
      try {
        _settings = AppSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        _settings = AppSettings.defaults();
      }
    }
    notifyListeners();
    scheduleMicrotask(() => PrayerNotificationSync.run(this));
  }

  Future<void> save(AppSettings s) async {
    _settings = s;
    await _prefs.setString(_key, jsonEncode(s.toJson()));
    notifyListeners();
    scheduleMicrotask(() => PrayerNotificationSync.run(this));
  }

  Future<void> reset() async {
    _settings = AppSettings.defaults();
    await _prefs.remove(_key);
    notifyListeners();
    scheduleMicrotask(() => PrayerNotificationSync.run(this));
  }

  String? exportBackupJson() => _prefs.getString(_key);

  Future<void> importBackupJson(String raw) async {
    final s = AppSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    await save(s);
  }

  CalculationParameters buildParams() {
    final base = _settings.calculationMethod.getParameters();
    base.adjustments = _settings.adjustments;
    return base;
  }
}

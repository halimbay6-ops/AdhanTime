import 'package:adhan/adhan.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';
import 'adhan_audio.dart';

class DuaScheduler {
  DuaScheduler(this._prefs);

  final SharedPreferences _prefs;
  static const _kMorning = 'dua_morning_day';
  static const _kEvening = 'dua_evening_day';

  Future<void> tick({
    required AppSettings settings,
    required PrayerTimes today,
  }) async {
    if (!settings.duaEnabled) return;
    final now = DateTime.now();
    final dayKey =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';

    if (settings.enableMorningDua) {
      final start = today.sunrise;
      final end = start.add(const Duration(minutes: 50));
      if (now.isAfter(start) && now.isBefore(end)) {
        if (_prefs.getString(_kMorning) != dayKey) {
          await _prefs.setString(_kMorning, dayKey);
          await AdhanAudio.instance.playMorningDua(customPath: settings.customMorningDuaPath);
          debugPrint('DuaScheduler: morning du\'a');
        }
      }
    }

    if (settings.enableEveningDua) {
      final start = today.maghrib;
      final end = start.add(const Duration(minutes: 50));
      if (now.isAfter(start) && now.isBefore(end)) {
        if (_prefs.getString(_kEvening) != dayKey) {
          await _prefs.setString(_kEvening, dayKey);
          await AdhanAudio.instance.playEveningDua(customPath: settings.customEveningDuaPath);
          debugPrint('DuaScheduler: evening du\'a');
        }
      }
    }
  }
}

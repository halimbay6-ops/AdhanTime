import 'package:adhan/adhan.dart';
import 'package:flutter/foundation.dart';

import 'notification_service.dart';
import 'settings_store.dart';

class PrayerNotificationSync {
  static Future<void> run(SettingsStore store) async {
    final s = store.settings;
    try {
      await NotificationService.instance.init();
      await NotificationService.instance.schedulePrayerDay(
        coordinates: Coordinates(s.latitude, s.longitude),
        params: store.buildParams(),
        settings: s,
      );
    } catch (e, st) {
      debugPrint('PrayerNotificationSync: $e\n$st');
    }
  }
}

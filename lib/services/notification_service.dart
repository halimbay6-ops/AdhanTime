import 'package:adhan/adhan.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/app_settings.dart';
import 'prayer_models.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const int _persistentId = 1;

  Future<void> init() async {
    if (_ready) return;
    tz.initializeTimeZones();
    try {
      final name = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(name));
    } catch (_) {
      try {
        tz.setLocalLocation(tz.getLocation('Asia/Riyadh'));
      } catch (_) {
        tz.setLocalLocation(tz.UTC);
      }
    }

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const settings = InitializationSettings(android: androidInit, iOS: iosInit);
    await _plugin.initialize(settings);

    // Create notification channels
    final androidPlugin =
        _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        'prayer_adhan',
        'تنبيهات الصلاة',
        description: 'تنبيه عند حلول وقت الصلاة',
        importance: Importance.high,
        enableVibration: true,
        playSound: true,
        showBadge: true,
      ),
    );
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        'prayer_times_persistent',
        'أوقات الصلاة',
        description: 'عرض أوقات الصلاة في الإشعارات',
        importance: Importance.low,
        enableVibration: false,
        playSound: false,
        showBadge: false,
      ),
    );
    _ready = true;
  }

  Future<bool> requestPermission() async {
    final android =
        _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    bool ok = true;
    if (android != null) {
      final n = await android.requestNotificationsPermission();
      ok = n ?? true;
    }
    await ios?.requestPermissions(alert: true, badge: true, sound: true);
    return ok;
  }

  /// Show the persistent always-visible prayer times notification with live countdown.
  Future<void> showPersistentNotification({
    required AppSettings settings,
    required PrayerTimes today,
  }) async {
    final prayers = flattenPrayers(today);
    final now = DateTime.now();

    // Find next prayer
    final remaining = prayers.where((p) => p.time.isAfter(now)).toList();
    final nextPrayer = remaining.isNotEmpty ? remaining.first : null;

    // Build all-times body
    final allTimes = prayers
        .map((p) => '${_prayerName(p.id, settings.languageCode)}  ${fmtTime(p.time, settings.timeFormat)}')
        .join('   ·   ');

    String title;
    String body;

    if (nextPrayer != null) {
      final diff = nextPrayer.time.difference(now);
      final h = diff.inHours;
      final m = diff.inMinutes % 60;
      final countdown = h > 0 ? '${h}h ${m}m' : '${m}m';
      final pName = _prayerName(nextPrayer.id, settings.languageCode);
      final pTime = fmtTime(nextPrayer.time, settings.timeFormat);
      title = switch (settings.languageCode) {
        'en' => '⏳ $pName in $countdown · $pTime',
        'fr' => '⏳ $pName dans $countdown · $pTime',
        _ => '⏳ $pName بعد $countdown · $pTime',
      };
      body = allTimes;
    } else {
      title = switch (settings.languageCode) {
        'en' => 'Prayer Times',
        'fr' => 'Horaires de prière',
        _ => 'أوقات الصلاة',
      };
      body = allTimes.isEmpty ? '—' : allTimes;
    }

    final android = AndroidNotificationDetails(
      'prayer_times_persistent',
      'أوقات الصلاة',
      channelDescription: 'عرض أوقات الصلاة في الإشعارات',
      importance: Importance.low,
      priority: Priority.low,
      ongoing: true,
      autoCancel: false,
      showWhen: nextPrayer != null,
      when: nextPrayer?.time.millisecondsSinceEpoch,
      usesChronometer: nextPrayer != null,
      chronometerCountDown: nextPrayer != null,
      enableVibration: false,
      playSound: false,
    );
    const ios = DarwinNotificationDetails(presentAlert: false, presentBadge: false, presentSound: false);
    final details = NotificationDetails(android: android, iOS: ios);
    await _plugin.show(_persistentId, title, body, details);
  }

  static String _prayerName(String id, String lang) {
    const names = {
      'ar': {'fajr': 'الفجر', 'dhuhr': 'الظهر', 'asr': 'العصر', 'maghrib': 'المغرب', 'isha': 'العشاء'},
      'en': {'fajr': 'Fajr', 'dhuhr': 'Dhuhr', 'asr': 'Asr', 'maghrib': 'Maghrib', 'isha': 'Isha'},
      'fr': {'fajr': 'Fajr', 'dhuhr': 'Dhuhr', 'asr': 'Asr', 'maghrib': 'Maghrib', 'isha': 'Isha'},
    };
    return names[lang]?[id] ?? names['ar']![id] ?? id;
  }

  Future<void> cancelPersistent() => _plugin.cancel(_persistentId);

  Future<void> cancelPrayerAlarms() async {
    for (var i = 2000; i <= 2020; i++) {
      await _plugin.cancel(i);
    }
  }

  Future<void> schedulePrayerDay({
    required Coordinates coordinates,
    required CalculationParameters params,
    required AppSettings settings,
  }) async {
    await cancelPrayerAlarms();
    if (settings.alertStyle == PrayerAlertStyle.silent || !settings.adhanEnabled) return;

    final now = DateTime.now();
    final todayDc = DateComponents(now.year, now.month, now.day);
    final tomorrow = now.add(const Duration(days: 1));
    final tomorrowDc = DateComponents(tomorrow.year, tomorrow.month, tomorrow.day);

    final ptToday = PrayerTimes(coordinates, todayDc, params);
    final ptTomorrow = PrayerTimes(coordinates, tomorrowDc, params);

    final candidates = [
      ...flattenPrayers(ptToday),
      flattenPrayers(ptTomorrow).firstWhere((e) => e.id == 'fajr'),
    ];

    var nid = 2000;
    for (final p in candidates) {
      if (settings.prayerNotifications[p.id] != true) continue;
      if (!p.time.isAfter(now)) continue;

      final when = tz.TZDateTime.from(p.time, tz.local);
      final android = AndroidNotificationDetails(
        'prayer_adhan',
        'تنبيهات الصلاة',
        channelDescription: 'تذكير بأوقات الصلوات',
        importance: Importance.high,
        priority: Priority.high,
        playSound: settings.alertStyle == PrayerAlertStyle.fullAdhan,
        enableVibration: settings.vibrationEnabled,
        fullScreenIntent: true,
        category: AndroidNotificationCategory.alarm,
        sound: settings.alertStyle == PrayerAlertStyle.fullAdhan
            ? const RawResourceAndroidNotificationSound('adhan_full')
            : null,
      );
      const ios = DarwinNotificationDetails(presentSound: true, presentAlert: true, presentBadge: true);
      final details = NotificationDetails(android: android, iOS: ios);

      try {
        final pName = _prayerName(p.id, settings.languageCode);
        final pTitle = switch (settings.languageCode) {
          'en' => 'Time for $pName',
          'fr' => 'Heure de $pName',
          _ => 'حان وقت $pName',
        };
        await _plugin.zonedSchedule(
          nid++,
          pTitle,
          fmtTime(p.time, settings.timeFormat),
          when,
          details,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        );
      } catch (e) {
        debugPrint('schedule error: $e');
      }
    }
  }

  static String fmtTime(DateTime t, TimeFormat f) {
    if (f == TimeFormat.h24) {
      return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    }
    final h = t.hour > 12 ? t.hour - 12 : (t.hour == 0 ? 12 : t.hour);
    final m = t.minute.toString().padLeft(2, '0');
    final suffix = t.hour >= 12 ? 'م' : 'ص';
    return '$h:$m $suffix';
  }
}

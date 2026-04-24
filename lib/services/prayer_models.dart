import 'package:adhan/adhan.dart';

class NamedPrayerTime {
  NamedPrayerTime({
    required this.id,
    required this.labelAr,
    required this.time,
    required this.isDayPortion,
  });

  final String id;
  final String labelAr;
  final DateTime time;
  final bool isDayPortion;
}

class NextPrayerInfo {
  NextPrayerInfo({
    required this.id,
    required this.labelAr,
    required this.at,
    required this.progress,
  });

  final String id;
  final String labelAr;
  final DateTime at;
  final double progress;
}

/// Returns all 6 time points including sunrise (used for sunrise/sunset display cards).
List<NamedPrayerTime> flattenAll(PrayerTimes pt) => [
      NamedPrayerTime(id: 'fajr', labelAr: 'الفجر', time: pt.fajr, isDayPortion: false),
      NamedPrayerTime(id: 'sunrise', labelAr: 'الشروق', time: pt.sunrise, isDayPortion: true),
      NamedPrayerTime(id: 'dhuhr', labelAr: 'الظهر', time: pt.dhuhr, isDayPortion: true),
      NamedPrayerTime(id: 'asr', labelAr: 'العصر', time: pt.asr, isDayPortion: true),
      NamedPrayerTime(id: 'maghrib', labelAr: 'المغرب', time: pt.maghrib, isDayPortion: false),
      NamedPrayerTime(id: 'isha', labelAr: 'العشاء', time: pt.isha, isDayPortion: false),
    ];

/// Returns 5 salat rows (no sunrise) used for the prayer list.
List<NamedPrayerTime> flattenPrayers(PrayerTimes pt) => [
      NamedPrayerTime(id: 'fajr', labelAr: 'الفجر', time: pt.fajr, isDayPortion: false),
      NamedPrayerTime(id: 'dhuhr', labelAr: 'الظهر', time: pt.dhuhr, isDayPortion: true),
      NamedPrayerTime(id: 'asr', labelAr: 'العصر', time: pt.asr, isDayPortion: true),
      NamedPrayerTime(id: 'maghrib', labelAr: 'المغرب', time: pt.maghrib, isDayPortion: false),
      NamedPrayerTime(id: 'isha', labelAr: 'العشاء', time: pt.isha, isDayPortion: false),
    ];

NextPrayerInfo? computeNextPrayer(PrayerTimes today, PrayerTimes tomorrow, DateTime now) {
  final todayList = flattenPrayers(today)..sort((a, b) => a.time.compareTo(b.time));

  NamedPrayerTime? previous;
  for (final p in todayList) {
    if (p.time.isAfter(now)) {
      final start = previous?.time;
      double progress = 0;
      if (start != null) {
        final total = p.time.difference(start).inSeconds;
        final done = now.difference(start).inSeconds;
        if (total > 0) progress = (done / total).clamp(0.0, 1.0);
      }
      return NextPrayerInfo(id: p.id, labelAr: p.labelAr, at: p.time, progress: progress);
    }
    previous = p;
  }

  final fajrTomorrow = flattenPrayers(tomorrow).firstWhere((e) => e.id == 'fajr');
  final lastToday = todayList.last;
  final start = lastToday.time;
  final end = fajrTomorrow.time;
  final total = end.difference(start).inSeconds;
  final done = now.difference(start).inSeconds;
  final progress = total > 0 ? (done / total).clamp(0.0, 1.0) : 0.0;
  return NextPrayerInfo(
    id: 'fajr',
    labelAr: 'الفجر',
    at: fajrTomorrow.time,
    progress: progress,
  );
}

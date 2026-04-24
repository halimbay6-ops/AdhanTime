import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';

import '../models/app_settings.dart';

/// Always uses Western (ASCII) digits regardless of locale.
String formatTime(DateTime t, TimeFormat f) {
  if (f == TimeFormat.h24) {
    return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  }
  final h = t.hour > 12 ? t.hour - 12 : (t.hour == 0 ? 12 : t.hour);
  final m = t.minute.toString().padLeft(2, '0');
  final suffix = t.hour >= 12 ? 'م' : 'ص';
  return '$h:$m $suffix';
}

/// Format time with AM/PM depending on language.
String formatTimeLocale(DateTime t, TimeFormat f, String lang) {
  if (f == TimeFormat.h24) {
    return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  }
  final h = t.hour > 12 ? t.hour - 12 : (t.hour == 0 ? 12 : t.hour);
  final m = t.minute.toString().padLeft(2, '0');
  final suffix = lang == 'ar'
      ? (t.hour >= 12 ? 'م' : 'ص')
      : (t.hour >= 12 ? 'PM' : 'AM');
  return '$h:$m $suffix';
}

String formatGregorianDate(DateTime d, String langCode) {
  return DateFormat.yMMMMd(langCode == 'ar' ? 'en' : langCode).format(d);
}

String formatHijriHeader(DateTime d, {String langCode = 'ar'}) {
  HijriCalendar.setLocal('ar');
  final h = HijriCalendar.fromDate(d);
  if (langCode == 'ar') {
    return '${h.dayWeName}، ${h.hDay} ${h.longMonthName} ${h.hYear} هـ';
  }
  return '${h.hDay} ${h.longMonthName} ${h.hYear} AH';
}

String formatDurationCountdown(Duration d) {
  if (d.isNegative) return '00:00:00';
  final h = d.inHours.toString().padLeft(2, '0');
  final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$h:$m:$s';
}

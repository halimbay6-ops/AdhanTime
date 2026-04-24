import 'package:adhan/adhan.dart';

import '../l10n/strings.dart';

enum CalendarDisplay { hijri, gregorian }

enum TimeFormat { h12, h24 }

enum PrayerAlertStyle { fullAdhan, shortBeep, silent }

enum AdhanVoice { makkah, abdulBasit }

enum RepeatAlert { never, daily }

enum AppFont { cairo, amiri }

class AppSettings {
  const AppSettings({
    required this.cityLabel,
    required this.cityLabels,
    required this.timezoneId,
    required this.latitude,
    required this.longitude,
    required this.useAutoLocation,
    required this.calendarDisplay,
    required this.languageCode,
    required this.timeFormat,
    required this.calculationMethod,
    required this.adjustments,
    required this.alertStyle,
    required this.adhanVoice,
    required this.repeatAlert,
    required this.vibrationEnabled,
    required this.accentColorArgb,
    required this.font,
    required this.prayerNotifications,
    required this.enableMorningDua,
    required this.enableEveningDua,
    required this.adhanEnabled,
    required this.duaEnabled,
    required this.useManualPrayerTimes,
    required this.manualPrayerTimes,
    required this.customAdhanPath,
    required this.customMorningDuaPath,
    required this.customEveningDuaPath,
  });

  factory AppSettings.defaults() => AppSettings(
        cityLabel: 'مكة المكرمة، السعودية',
        cityLabels: const {'ar': 'مكة المكرمة، السعودية', 'en': 'Mecca, Saudi Arabia', 'fr': 'La Mecque, Arabie Saoudite'},
        timezoneId: 'Asia/Riyadh',
        latitude: 21.4225241,
        longitude: 39.8261819,
        useAutoLocation: true,
        calendarDisplay: CalendarDisplay.hijri,
        languageCode: 'ar',
        timeFormat: TimeFormat.h12,
        calculationMethod: CalculationMethod.egyptian,
        adjustments: PrayerAdjustments(),
        alertStyle: PrayerAlertStyle.fullAdhan,
        adhanVoice: AdhanVoice.abdulBasit,
        repeatAlert: RepeatAlert.never,
        vibrationEnabled: true,
        accentColorArgb: 0xFF2E7D32,
        font: AppFont.cairo,
        prayerNotifications: {
          'fajr': true,
          'dhuhr': true,
          'asr': true,
          'maghrib': true,
          'isha': true,
        },
        enableMorningDua: true,
        enableEveningDua: true,
        adhanEnabled: true,
        duaEnabled: true,
        useManualPrayerTimes: false,
        manualPrayerTimes: {},
        customAdhanPath: null,
        customMorningDuaPath: null,
        customEveningDuaPath: null,
      );

  final String cityLabel;
  final Map<String, String> cityLabels;
  final String timezoneId;
  final double latitude;
  final double longitude;
  final bool useAutoLocation;
  final CalendarDisplay calendarDisplay;
  final String languageCode;
  final TimeFormat timeFormat;
  final CalculationMethod calculationMethod;
  final PrayerAdjustments adjustments;
  final PrayerAlertStyle alertStyle;
  final AdhanVoice adhanVoice;
  final RepeatAlert repeatAlert;
  final bool vibrationEnabled;
  final int accentColorArgb;
  final AppFont font;
  final Map<String, bool> prayerNotifications;
  final bool enableMorningDua;
  final bool enableEveningDua;
  final bool adhanEnabled;
  final bool duaEnabled;
  final bool useManualPrayerTimes;
  final Map<String, String?> manualPrayerTimes; // 'fajr' -> '04:30'
  final String? customAdhanPath;
  final String? customMorningDuaPath;
  final String? customEveningDuaPath;

  String tr(String key) => AppStrings.t(languageCode, key);

  bool get isRtl => languageCode == 'ar';

  String get localCityLabel =>
      cityLabels[languageCode] ?? cityLabels['ar'] ?? cityLabel;

  AppSettings copyWith({
    String? cityLabel,
    Map<String, String>? cityLabels,
    String? timezoneId,
    double? latitude,
    double? longitude,
    bool? useAutoLocation,
    CalendarDisplay? calendarDisplay,
    String? languageCode,
    TimeFormat? timeFormat,
    CalculationMethod? calculationMethod,
    PrayerAdjustments? adjustments,
    PrayerAlertStyle? alertStyle,
    AdhanVoice? adhanVoice,
    RepeatAlert? repeatAlert,
    bool? vibrationEnabled,
    int? accentColorArgb,
    AppFont? font,
    Map<String, bool>? prayerNotifications,
    bool? enableMorningDua,
    bool? enableEveningDua,
    bool? adhanEnabled,
    bool? duaEnabled,
    bool? useManualPrayerTimes,
    Map<String, String?>? manualPrayerTimes,
    Object? customAdhanPath = _sentinel,
    Object? customMorningDuaPath = _sentinel,
    Object? customEveningDuaPath = _sentinel,
  }) {
    return AppSettings(
      cityLabel: cityLabel ?? this.cityLabel,
      cityLabels: cityLabels ?? Map.from(this.cityLabels),
      timezoneId: timezoneId ?? this.timezoneId,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      useAutoLocation: useAutoLocation ?? this.useAutoLocation,
      calendarDisplay: calendarDisplay ?? this.calendarDisplay,
      languageCode: languageCode ?? this.languageCode,
      timeFormat: timeFormat ?? this.timeFormat,
      calculationMethod: calculationMethod ?? this.calculationMethod,
      adjustments: adjustments ?? this.adjustments,
      alertStyle: alertStyle ?? this.alertStyle,
      adhanVoice: adhanVoice ?? this.adhanVoice,
      repeatAlert: repeatAlert ?? this.repeatAlert,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      accentColorArgb: accentColorArgb ?? this.accentColorArgb,
      font: font ?? this.font,
      prayerNotifications: prayerNotifications ?? Map.from(this.prayerNotifications),
      enableMorningDua: enableMorningDua ?? this.enableMorningDua,
      enableEveningDua: enableEveningDua ?? this.enableEveningDua,
      adhanEnabled: adhanEnabled ?? this.adhanEnabled,
      duaEnabled: duaEnabled ?? this.duaEnabled,
      useManualPrayerTimes: useManualPrayerTimes ?? this.useManualPrayerTimes,
      manualPrayerTimes: manualPrayerTimes ?? Map.from(this.manualPrayerTimes),
      customAdhanPath: customAdhanPath == _sentinel ? this.customAdhanPath : customAdhanPath as String?,
      customMorningDuaPath:
          customMorningDuaPath == _sentinel ? this.customMorningDuaPath : customMorningDuaPath as String?,
      customEveningDuaPath:
          customEveningDuaPath == _sentinel ? this.customEveningDuaPath : customEveningDuaPath as String?,
    );
  }

  static const Object _sentinel = Object();

  Map<String, dynamic> toJson() => {
        'cityLabel': cityLabel,
        'cityLabels': cityLabels,
        'timezoneId': timezoneId,
        'latitude': latitude,
        'longitude': longitude,
        'useAutoLocation': useAutoLocation,
        'calendarDisplay': calendarDisplay.index,
        'languageCode': languageCode,
        'timeFormat': timeFormat.index,
        'calculationMethod': calculationMethod.index,
        'adj': {
          'fajr': adjustments.fajr,
          'sunrise': adjustments.sunrise,
          'dhuhr': adjustments.dhuhr,
          'asr': adjustments.asr,
          'maghrib': adjustments.maghrib,
          'isha': adjustments.isha,
        },
        'alertStyle': alertStyle.index,
        'adhanVoice': adhanVoice.index,
        'repeatAlert': repeatAlert.index,
        'vibrationEnabled': vibrationEnabled,
        'accentColorArgb': accentColorArgb,
        'font': font.index,
        'prayerNotifications': prayerNotifications,
        'enableMorningDua': enableMorningDua,
        'enableEveningDua': enableEveningDua,
        'adhanEnabled': adhanEnabled,
        'duaEnabled': duaEnabled,
        'useManualPrayerTimes': useManualPrayerTimes,
        'manualPrayerTimes': manualPrayerTimes,
        'customAdhanPath': customAdhanPath,
        'customMorningDuaPath': customMorningDuaPath,
        'customEveningDuaPath': customEveningDuaPath,
      };

  static AppSettings fromJson(Map<String, dynamic> j) {
    final adj = (j['adj'] as Map?)?.cast<String, dynamic>() ?? {};
    T pickEnum<T extends Enum>(List<T> values, int? i, T fallback) {
      if (i == null || i < 0 || i >= values.length) return fallback;
      return values[i];
    }

    final def = AppSettings.defaults();
    final notifRaw = (j['prayerNotifications'] as Map?)?.cast<String, dynamic>() ?? {};
    final notif = <String, bool>{...def.prayerNotifications};
    for (final e in notifRaw.entries) {
      if (e.value is bool) notif[e.key] = e.value as bool;
    }

    final manualRaw = (j['manualPrayerTimes'] as Map?)?.cast<String, dynamic>() ?? {};
    final manual = manualRaw.map((k, v) => MapEntry(k, v as String?));

    final cityLabelsRaw = (j['cityLabels'] as Map?)?.cast<String, dynamic>() ?? {};
    final cityLabels = cityLabelsRaw.map((k, v) => MapEntry(k, v as String));

    return AppSettings(
      cityLabel: j['cityLabel'] as String? ?? def.cityLabel,
      cityLabels: cityLabels.isEmpty ? def.cityLabels : cityLabels,
      timezoneId: j['timezoneId'] as String? ?? def.timezoneId,
      latitude: (j['latitude'] as num?)?.toDouble() ?? def.latitude,
      longitude: (j['longitude'] as num?)?.toDouble() ?? def.longitude,
      useAutoLocation: j['useAutoLocation'] as bool? ?? def.useAutoLocation,
      calendarDisplay: pickEnum(CalendarDisplay.values, j['calendarDisplay'] as int?, def.calendarDisplay),
      languageCode: j['languageCode'] as String? ?? 'ar',
      timeFormat: pickEnum(TimeFormat.values, j['timeFormat'] as int?, def.timeFormat),
      calculationMethod: pickEnum(
        CalculationMethod.values,
        j['calculationMethod'] as int?,
        def.calculationMethod,
      ),
      adjustments: PrayerAdjustments(
        fajr: (adj['fajr'] as num?)?.toInt() ?? 0,
        sunrise: (adj['sunrise'] as num?)?.toInt() ?? 0,
        dhuhr: (adj['dhuhr'] as num?)?.toInt() ?? 0,
        asr: (adj['asr'] as num?)?.toInt() ?? 0,
        maghrib: (adj['maghrib'] as num?)?.toInt() ?? 0,
        isha: (adj['isha'] as num?)?.toInt() ?? 0,
      ),
      alertStyle: pickEnum(PrayerAlertStyle.values, j['alertStyle'] as int?, def.alertStyle),
      adhanVoice: pickEnum(AdhanVoice.values, j['adhanVoice'] as int?, def.adhanVoice),
      repeatAlert: pickEnum(RepeatAlert.values, j['repeatAlert'] as int?, def.repeatAlert),
      vibrationEnabled: j['vibrationEnabled'] as bool? ?? true,
      accentColorArgb: (j['accentColorArgb'] as int?) ?? 0xFF2E7D32,
      font: pickEnum(AppFont.values, j['font'] as int?, def.font),
      prayerNotifications: notif,
      enableMorningDua: j['enableMorningDua'] as bool? ?? true,
      enableEveningDua: j['enableEveningDua'] as bool? ?? true,
      adhanEnabled: j['adhanEnabled'] as bool? ?? true,
      duaEnabled: j['duaEnabled'] as bool? ?? true,
      useManualPrayerTimes: j['useManualPrayerTimes'] as bool? ?? false,
      manualPrayerTimes: manual,
      customAdhanPath: j['customAdhanPath'] as String?,
      customMorningDuaPath: j['customMorningDuaPath'] as String?,
      customEveningDuaPath: j['customEveningDuaPath'] as String?,
    );
  }
}

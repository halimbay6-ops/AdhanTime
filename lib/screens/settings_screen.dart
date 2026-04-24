import 'dart:convert';
import 'dart:io';

import 'package:adhan/adhan.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/app_settings.dart';
import '../services/adhan_audio.dart';
import '../services/settings_store.dart';
import '../utils/calculation_labels.dart';
import 'city_sheet.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<SettingsStore>();
    final s = store.settings;
    final accent = Color(s.accentColorArgb);
    final isRtl = s.isRtl;

    return Directionality(
      textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xFF0B1220),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(s.tr('settings')),
          centerTitle: true,
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
          children: [
            // ══ GENERAL ══
            _SectionTitle(s.tr('general'), accent),
            _Tile(
              icon: Icons.location_on_outlined,
              title: s.tr('location'),
              subtitle: s.cityLabel,
              onTap: () => showCitySheet(context),
            ),
            _Tile(
              icon: Icons.calendar_month_outlined,
              title: s.tr('calendar'),
              subtitle: s.calendarDisplay == CalendarDisplay.hijri ? s.tr('hijri') : s.tr('gregorian'),
              onTap: () => _pickEnum<CalendarDisplay>(
                context, s,
                title: s.tr('calendar'),
                values: CalendarDisplay.values,
                labels: [s.tr('hijri'), s.tr('gregorian')],
                current: s.calendarDisplay,
                onDone: (v) => store.save(s.copyWith(calendarDisplay: v)),
              ),
            ),
            _Tile(
              icon: Icons.language,
              title: s.tr('language'),
              subtitle: s.languageCode == 'ar' ? s.tr('arabic') : s.languageCode == 'en' ? s.tr('english') : s.tr('french'),
              onTap: () => _pickLang(context, store, s),
            ),
            _Tile(
              icon: Icons.schedule,
              title: s.tr('time_format'),
              subtitle: s.timeFormat == TimeFormat.h12 ? s.tr('h12') : s.tr('h24'),
              onTap: () => _pickEnum<TimeFormat>(
                context, s,
                title: s.tr('time_format'),
                values: TimeFormat.values,
                labels: [s.tr('h12'), s.tr('h24')],
                current: s.timeFormat,
                onDone: (v) => store.save(s.copyWith(timeFormat: v)),
              ),
            ),

            // ══ PRAYER TIMES ══
            _SectionTitle(s.tr('prayer_times_section'), accent),
            // Auto / Manual toggle
            _SwitchRow(
              icon: Icons.auto_mode,
              title: s.tr('prayer_mode'),
              subtitle: s.useManualPrayerTimes ? s.tr('manual_mode') : s.tr('auto_mode'),
              value: !s.useManualPrayerTimes,
              accent: accent,
              onChanged: (v) => store.save(s.copyWith(useManualPrayerTimes: !v)),
            ),
            if (!s.useManualPrayerTimes) ...[
              _Tile(
                icon: Icons.calculate_outlined,
                title: s.tr('calc_method'),
                subtitle: calculationMethodAr(s.calculationMethod),
                onTap: () => _pickMethod(context, store, s),
              ),
              _Tile(
                icon: Icons.tune,
                title: s.tr('manual_adjustments'),
                subtitle: _adjSummary(s),
                onTap: () => _manualAdjust(context, store, s),
              ),
            ] else
              _Tile(
                icon: Icons.access_time,
                title: 'أوقات يدوية',
                subtitle: 'اضغط لتعديل كل صلاة',
                onTap: () => _manualTimePicker(context, store, s),
              ),

            // ══ ADHAN ══
            _SectionTitle(s.tr('adhan_section'), accent),
            _SwitchRow(
              icon: Icons.campaign_outlined,
              title: s.tr('adhan_enabled'),
              value: s.adhanEnabled,
              accent: accent,
              onChanged: (v) => store.save(s.copyWith(adhanEnabled: v)),
            ),
            if (s.adhanEnabled) ...[
              _Tile(
                icon: Icons.volume_up_outlined,
                title: s.tr('alert_type'),
                subtitle: s.alertStyle == PrayerAlertStyle.fullAdhan
                    ? s.tr('full_adhan')
                    : s.alertStyle == PrayerAlertStyle.shortBeep
                        ? s.tr('short_beep')
                        : s.tr('silent'),
                onTap: () => _pickEnum<PrayerAlertStyle>(
                  context, s,
                  title: s.tr('alert_type'),
                  values: PrayerAlertStyle.values,
                  labels: [s.tr('full_adhan'), s.tr('short_beep'), s.tr('silent')],
                  current: s.alertStyle,
                  onDone: (v) => store.save(s.copyWith(alertStyle: v)),
                ),
              ),
              _Tile(
                icon: Icons.mic_none_rounded,
                title: s.tr('adhan_voice'),
                subtitle: s.adhanVoice == AdhanVoice.makkah ? s.tr('makkah_voice') : s.tr('basit_voice'),
                onTap: () => _pickEnum<AdhanVoice>(
                  context, s,
                  title: s.tr('adhan_voice'),
                  values: AdhanVoice.values,
                  labels: [s.tr('makkah_voice'), s.tr('basit_voice')],
                  current: s.adhanVoice,
                  onDone: (v) => store.save(s.copyWith(adhanVoice: v)),
                ),
              ),
              _AudioPickerSection(
                title: s.tr('adhan_from_storage'),
                icon: Icons.audio_file_outlined,
                currentPath: s.customAdhanPath,
                accent: accent,
                onPick: () async {
                  final path = await _pickAudio();
                  if (path != null) await store.save(s.copyWith(customAdhanPath: path));
                },
                onPlay: () => s.customAdhanPath != null
                    ? AdhanAudio.instance.playFromPath(s.customAdhanPath!)
                    : AdhanAudio.instance.playAdhan(s.adhanVoice),
                onStop: () => AdhanAudio.instance.stop(),
                onClear: () => store.save(s.copyWith(customAdhanPath: null)),
              ),
              _SwitchRow(
                icon: Icons.repeat,
                title: s.tr('repeat_alert'),
                subtitle: s.repeatAlert == RepeatAlert.never ? s.tr('repeat_never') : s.tr('repeat_daily'),
                value: s.repeatAlert == RepeatAlert.daily,
                accent: accent,
                onChanged: (v) => store.save(s.copyWith(repeatAlert: v ? RepeatAlert.daily : RepeatAlert.never)),
              ),
              _SwitchRow(
                icon: Icons.vibration,
                title: s.tr('vibration'),
                value: s.vibrationEnabled,
                accent: accent,
                onChanged: (v) => store.save(s.copyWith(vibrationEnabled: v)),
              ),
            ],

            // ══ DUA ══
            _SectionTitle(s.tr('dua_section'), accent),
            _SwitchRow(
              icon: Icons.wb_twilight_rounded,
              title: s.tr('dua_enabled'),
              value: s.duaEnabled,
              accent: accent,
              onChanged: (v) => store.save(s.copyWith(duaEnabled: v)),
            ),
            if (s.duaEnabled) ...[
              _SwitchRow(
                icon: Icons.wb_sunny_outlined,
                title: s.tr('enable_morning_dua'),
                value: s.enableMorningDua,
                accent: accent,
                onChanged: (v) => store.save(s.copyWith(enableMorningDua: v)),
              ),
              _AudioPickerSection(
                title: s.tr('morning_dua'),
                icon: Icons.wb_sunny_outlined,
                currentPath: s.customMorningDuaPath,
                accent: accent,
                onPick: () async {
                  final path = await _pickAudio();
                  if (path != null) await store.save(s.copyWith(customMorningDuaPath: path));
                },
                onPlay: () => AdhanAudio.instance.playMorningDua(customPath: s.customMorningDuaPath),
                onStop: () => AdhanAudio.instance.stop(),
                onClear: () => store.save(s.copyWith(customMorningDuaPath: null)),
              ),
              _SwitchRow(
                icon: Icons.nights_stay_outlined,
                title: s.tr('enable_evening_dua'),
                value: s.enableEveningDua,
                accent: accent,
                onChanged: (v) => store.save(s.copyWith(enableEveningDua: v)),
              ),
              _AudioPickerSection(
                title: s.tr('evening_dua'),
                icon: Icons.nights_stay_outlined,
                currentPath: s.customEveningDuaPath,
                accent: accent,
                onPick: () async {
                  final path = await _pickAudio();
                  if (path != null) await store.save(s.copyWith(customEveningDuaPath: path));
                },
                onPlay: () => AdhanAudio.instance.playEveningDua(customPath: s.customEveningDuaPath),
                onStop: () => AdhanAudio.instance.stop(),
                onClear: () => store.save(s.copyWith(customEveningDuaPath: null)),
              ),
            ],

            // ══ APPEARANCE ══
            _SectionTitle(s.tr('appearance'), accent),
            _Tile(
              icon: Icons.palette_outlined,
              title: s.tr('accent_color'),
              subtitle: '',
              trailing: CircleAvatar(radius: 14, backgroundColor: accent),
              onTap: () => _pickAccent(context, store, s),
            ),
            _Tile(
              icon: Icons.text_fields,
              title: s.tr('font'),
              subtitle: s.font == AppFont.cairo ? 'Cairo' : 'Amiri',
              onTap: () => _pickEnum<AppFont>(
                context, s,
                title: s.tr('font'),
                values: AppFont.values,
                labels: const ['Cairo', 'Amiri'],
                current: s.font,
                onDone: (v) => store.save(s.copyWith(font: v)),
              ),
            ),

            // ══ OTHER ══
            _SectionTitle(s.tr('other'), accent),
            _Tile(
              icon: Icons.cloud_upload_outlined,
              title: s.tr('backup'),
              subtitle: '',
              onTap: () async {
                final raw = store.exportBackupJson() ?? jsonEncode(s.toJson());
                await Share.share(raw, subject: 'AdhanTime backup');
              },
            ),
            _Tile(
              icon: Icons.cloud_download_outlined,
              title: s.tr('restore'),
              subtitle: '',
              onTap: () => _importJson(context, store, s),
            ),
            _Tile(
              icon: Icons.share,
              title: s.tr('share_app'),
              subtitle: '',
              onTap: () {
                final msg = switch (s.languageCode) {
                  'en' => '🕌 AdhanTime — Prayer Times App\nDownload free:\nhttps://adhantime-app.github.io',
                  'fr' => '🕌 AdhanTime — Horaires de prière\nTéléchargement gratuit:\nhttps://adhantime-app.github.io',
                  _ => '🕌 تطبيق AdhanTime لأوقات الصلاة\nحمّله مجانًا:\nhttps://adhantime-app.github.io',
                };
                Share.share(msg, subject: 'AdhanTime');
              },
            ),
            _Tile(
              icon: Icons.star_outline,
              title: s.tr('rate_app'),
              subtitle: '',
              onTap: () {
                final uri = !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS
                    ? Uri.parse('https://apps.apple.com/app/id0000000000')
                    : Uri.parse('https://play.google.com/store/apps/details?id=com.example.adhantime');
                launchUrl(uri, mode: LaunchMode.externalApplication);
              },
            ),
            _Tile(
              icon: Icons.info_outline,
              title: s.tr('about'),
              subtitle: '',
              onTap: () => _about(context, s),
            ),
            const SizedBox(height: 24),
            TextButton(
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text(s.tr('reset_settings')),
                    content: Text(s.tr('confirm_reset')),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(s.tr('cancel'))),
                      TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(s.tr('confirm'))),
                    ],
                  ),
                );
                if (ok == true && context.mounted) await store.reset();
              },
              child: Text(s.tr('reset_settings'), style: const TextStyle(color: Colors.redAccent)),
            ),
          ],
        ),
      ),
    );
  }

  static Future<String?> _pickAudio() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.audio,
        allowMultiple: false,
      );
      return result?.files.single.path;
    } catch (e) {
      return null;
    }
  }

  static String _adjSummary(AppSettings s) {
    final a = s.adjustments;
    return 'ف${a.fajr > 0 ? '+' : ''}${a.fajr} ظ${a.dhuhr > 0 ? '+' : ''}${a.dhuhr} ع${a.asr > 0 ? '+' : ''}${a.asr} م${a.maghrib > 0 ? '+' : ''}${a.maghrib} ع${a.isha > 0 ? '+' : ''}${a.isha}';
  }

  static Future<void> _pickLang(BuildContext context, SettingsStore store, AppSettings s) async {
    await _sheet(
      context,
      title: s.tr('language'),
      items: [
        ('ar', s.tr('arabic'), s.languageCode == 'ar'),
        ('en', s.tr('english'), s.languageCode == 'en'),
        ('fr', s.tr('french'), s.languageCode == 'fr'),
      ],
      onTap: (code) => store.save(s.copyWith(languageCode: code)),
    );
  }

  static Future<void> _pickMethod(BuildContext context, SettingsStore store, AppSettings s) async {
    final methods = orderedMethods();
    final labels = methods.map(calculationMethodAr).toList();
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF121A2B),
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: methods.length,
          itemBuilder: (_, i) {
            final m = methods[i];
            return ListTile(
              title: Text(labels[i], style: const TextStyle(color: Colors.white)),
              trailing: s.calculationMethod == m ? const Icon(Icons.check, color: Colors.green) : null,
              onTap: () async {
                await store.save(s.copyWith(calculationMethod: m));
                if (ctx.mounted) Navigator.pop(ctx);
              },
            );
          },
        ),
      ),
    );
  }

  static Future<void> _manualAdjust(BuildContext context, SettingsStore store, AppSettings s) async {
    final prayers = [
      ('fajr', 'الفجر', s.adjustments.fajr),
      ('sunrise', 'الشروق', s.adjustments.sunrise),
      ('dhuhr', 'الظهر', s.adjustments.dhuhr),
      ('asr', 'العصر', s.adjustments.asr),
      ('maghrib', 'المغرب', s.adjustments.maghrib),
      ('isha', 'العشاء', s.adjustments.isha),
    ];
    final values = {for (final p in prayers) p.$1: p.$3};

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setState) {
          Widget row(String id, String label) {
            final val = values[id] ?? 0;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  SizedBox(width: 60, child: Text(label, style: const TextStyle(fontSize: 15))),
                  IconButton(
                    onPressed: () => setState(() => values[id] = (values[id] ?? 0) - 1),
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  SizedBox(
                    width: 48,
                    child: Text(
                      '${val > 0 ? '+' : ''}$val دق',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: val == 0 ? Colors.grey : Colors.green,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => setState(() => values[id] = (values[id] ?? 0) + 1),
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
            );
          }

          return AlertDialog(
            title: Text(s.tr('manual_adjustments')),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final p in prayers) row(p.$1, p.$2),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: Text(s.tr('cancel'))),
              TextButton(
                onPressed: () async {
                  await store.save(
                    s.copyWith(
                      adjustments: PrayerAdjustments(
                        fajr: values['fajr'] ?? 0,
                        sunrise: values['sunrise'] ?? 0,
                        dhuhr: values['dhuhr'] ?? 0,
                        asr: values['asr'] ?? 0,
                        maghrib: values['maghrib'] ?? 0,
                        isha: values['isha'] ?? 0,
                      ),
                    ),
                  );
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: Text(s.tr('confirm')),
              ),
            ],
          );
        });
      },
    );
  }

  static Future<void> _manualTimePicker(BuildContext context, SettingsStore store, AppSettings s) async {
    final prayers = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];
    final labels = {'fajr': 'الفجر', 'dhuhr': 'الظهر', 'asr': 'العصر', 'maghrib': 'المغرب', 'isha': 'العشاء'};
    final values = Map<String, String?>.from(s.manualPrayerTimes);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF121A2B),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('أوقات يدوية', style: const TextStyle(color: Colors.white, fontSize: 18)),
                const SizedBox(height: 12),
                for (final id in prayers)
                  ListTile(
                    title: Text(labels[id]!, style: const TextStyle(color: Colors.white)),
                    trailing: Text(
                      values[id] ?? '—',
                      style: const TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                    onTap: () async {
                      final now = DateTime.now();
                      final current = values[id];
                      TimeOfDay initial = TimeOfDay.now();
                      if (current != null) {
                        final p = current.split(':');
                        if (p.length == 2) {
                          initial = TimeOfDay(hour: int.tryParse(p[0]) ?? now.hour, minute: int.tryParse(p[1]) ?? 0);
                        }
                      }
                      if (!ctx.mounted) return;
                      final picked = await showTimePicker(context: ctx, initialTime: initial);
                      if (picked != null) {
                        setState(() {
                          values[id] =
                              '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
                        });
                      }
                    },
                  ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () async {
                    await store.save(s.copyWith(manualPrayerTimes: values));
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: Text(s.tr('confirm')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Future<void> _pickAccent(BuildContext context, SettingsStore store, AppSettings s) async {
    const opts = [
      0xFF2E7D32, 0xFF1B5E20, 0xFF004D40, 0xFF00695C,
      0xFF0277BD, 0xFF3949AB, 0xFF6A1B9A, 0xFFC62828, 0xFFEF6C00,
    ];
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.tr('accent_color')),
        content: Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final c in opts)
              GestureDetector(
                onTap: () async {
                  await store.save(s.copyWith(accentColorArgb: c));
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: CircleAvatar(radius: 22, backgroundColor: Color(c)),
              ),
          ],
        ),
      ),
    );
  }

  static Future<void> _importJson(BuildContext context, SettingsStore store, AppSettings s) async {
    final ctrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.tr('paste_json')),
        content: TextField(controller: ctrl, maxLines: 6),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(s.tr('cancel'))),
          TextButton(
            onPressed: () async {
              try {
                await store.importBackupJson(ctrl.text.trim());
                if (ctx.mounted) Navigator.pop(ctx);
              } catch (_) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(s.tr('invalid_format'))),
                );
              }
            },
            child: Text(s.tr('import')),
          ),
        ],
      ),
    );
  }

  static Future<void> _about(BuildContext context, AppSettings s) async {
    final info = await PackageInfo.fromPlatform();
    if (!context.mounted) return;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('AdhanTime'),
        content: Text('${s.tr('app_name')} v${info.version}\nأوقات صلاة دقيقة، مصحف، قبلة، أذكار، أدعية.'),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text(s.tr('ok')))],
      ),
    );
  }

  static Future<void> _sheet(
    BuildContext context, {
    required String title,
    required List<(String, String, bool)> items,
    required void Function(String) onTap,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF121A2B),
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 18)),
            ),
            for (final item in items)
              ListTile(
                title: Text(item.$2, style: const TextStyle(color: Colors.white)),
                trailing: item.$3 ? const Icon(Icons.check, color: Colors.green) : null,
                onTap: () {
                  onTap(item.$1);
                  Navigator.pop(ctx);
                },
              ),
          ],
        ),
      ),
    );
  }

  static Future<void> _pickEnum<T extends Enum>(
    BuildContext context,
    AppSettings s, {
    required String title,
    required List<T> values,
    required List<String> labels,
    required T current,
    required void Function(T) onDone,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF121A2B),
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 18)),
            ),
            for (var i = 0; i < values.length; i++)
              ListTile(
                title: Text(labels[i], style: const TextStyle(color: Colors.white)),
                trailing: current == values[i] ? const Icon(Icons.check, color: Colors.green) : null,
                onTap: () {
                  onDone(values[i]);
                  Navigator.pop(ctx);
                },
              ),
          ],
        ),
      ),
    );
  }
}

// ── Audio picker section widget ──────────────────────────────────────────────

class _AudioPickerSection extends StatelessWidget {
  const _AudioPickerSection({
    required this.title,
    required this.icon,
    required this.currentPath,
    required this.accent,
    required this.onPick,
    required this.onPlay,
    required this.onStop,
    required this.onClear,
  });

  final String title;
  final IconData icon;
  final String? currentPath;
  final Color accent;
  final VoidCallback onPick;
  final VoidCallback onPlay;
  final VoidCallback onStop;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final fileName = currentPath != null ? File(currentPath!).uri.pathSegments.last : null;
    return Card(
      color: Colors.white.withValues(alpha: 0.05),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.white70, size: 20),
                const SizedBox(width: 8),
                Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
              ],
            ),
            if (fileName != null) ...[
              const SizedBox(height: 4),
              Text(fileName, style: TextStyle(color: Colors.white.withValues(alpha: 0.55), fontSize: 12)),
            ],
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _SmallBtn(icon: Icons.folder_open, label: 'اختيار', color: accent, onTap: onPick),
                const SizedBox(width: 8),
                _SmallBtn(icon: Icons.play_circle_outline, label: 'تشغيل', color: Colors.green, onTap: onPlay),
                const SizedBox(width: 8),
                _SmallBtn(icon: Icons.stop_circle_outlined, label: 'إيقاف', color: Colors.orange, onTap: onStop),
                if (currentPath != null) ...[
                  const SizedBox(width: 8),
                  _SmallBtn(icon: Icons.delete_outline, label: 'حذف', color: Colors.red.shade300, onTap: onClear),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SmallBtn extends StatelessWidget {
  const _SmallBtn({required this.icon, required this.label, required this.color, required this.onTap});

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 22),
          Text(label, style: TextStyle(color: color, fontSize: 10)),
        ],
      ),
    );
  }
}

// ── Helpers ──────────────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, this.accent);
  final String text;
  final Color accent;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 8),
        child: Text(text, style: TextStyle(color: accent, fontWeight: FontWeight.bold, fontSize: 15)),
      );
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Card(
        color: Colors.white.withValues(alpha: 0.05),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: ListTile(
          leading: Icon(icon, color: Colors.white70),
          title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
          subtitle: subtitle.isEmpty
              ? null
              : Text(subtitle, style: TextStyle(color: Colors.white.withValues(alpha: 0.55))),
          trailing: trailing ?? const Icon(Icons.chevron_left, color: Colors.white24),
          onTap: onTap,
        ),
      );
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.icon,
    required this.title,
    required this.value,
    required this.accent,
    required this.onChanged,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final Color accent;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile(
        value: value,
        onChanged: onChanged,
        secondary: Icon(icon, color: accent),
        title: Text(title, style: const TextStyle(color: Colors.white)),
        subtitle: subtitle == null ? null : Text(subtitle!, style: TextStyle(color: Colors.white54)),
        activeThumbColor: accent,
        contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      );
}

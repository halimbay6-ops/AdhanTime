import 'dart:async';
import 'dart:ui';

import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:timezone/timezone.dart' as tz;

import '../models/app_settings.dart';
import '../services/adhan_audio.dart';
import '../services/dua_scheduler.dart';
import '../services/notification_service.dart';
import '../services/prayer_models.dart';
import '../services/settings_store.dart';
import '../utils/formatters.dart';
import '../widgets/glass_card.dart';
import 'city_sheet.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _tick;
  late DateTime _now;
  String? _lastNextId;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final s = context.read<SettingsStore>().settings;
      setState(() => _now = _getCityTime(s.timezoneId));
      _updatePersistentNotif();
    });
  }

  DateTime _getCityTime(String tzId) {
    try {
      final loc = tz.getLocation(tzId);
      final t = tz.TZDateTime.now(loc);
      return DateTime(t.year, t.month, t.day, t.hour, t.minute, t.second, t.millisecond);
    } catch (_) {
      return DateTime.now();
    }
  }

  void _onTick() {
    if (!mounted) return;
    final store = context.read<SettingsStore>();
    final s = store.settings;
    final newNow = _getCityTime(s.timezoneId);
    setState(() => _now = newNow);
    final coords = Coordinates(s.latitude, s.longitude);
    final params = store.buildParams();
    final today = PrayerTimes.today(coords, params);
    final tomorrowDate = newNow.add(const Duration(days: 1));
    final tomorrow = PrayerTimes(
      coords,
      DateComponents(tomorrowDate.year, tomorrowDate.month, tomorrowDate.day),
      params,
    );
    final next = computeNextPrayer(today, tomorrow, newNow);
    final nextId = next?.id;

    // Detect prayer time transition → play adhan
    if (_lastNextId != null && nextId != _lastNextId && s.adhanEnabled) {
      final arrivedPrayer = flattenPrayers(today).firstWhere(
        (p) => p.id == _lastNextId,
        orElse: () => NamedPrayerTime(id: '', labelAr: '', time: DateTime.now(), isDayPortion: false),
      );
      if (arrivedPrayer.id.isNotEmpty && s.prayerNotifications[arrivedPrayer.id] == true) {
        if (s.alertStyle != PrayerAlertStyle.silent) {
          AdhanAudio.instance.playAdhan(s.adhanVoice, customPath: s.customAdhanPath);
        }
      }
    }
    _lastNextId = nextId;

    // Morning / Evening dua scheduling
    final dua = context.read<DuaScheduler>();
    dua.tick(settings: s, today: today);

    // Refresh persistent notification every minute
    if (newNow.second == 0) {
      _updatePersistentNotif();
    }
  }

  Future<void> _updatePersistentNotif() async {
    if (!mounted) return;
    final store = context.read<SettingsStore>();
    final s = store.settings;
    final coords = Coordinates(s.latitude, s.longitude);
    final params = store.buildParams();
    final today = PrayerTimes.today(coords, params);
    await NotificationService.instance.showPersistentNotification(settings: s, today: today);
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<SettingsStore>();
    final s = store.settings;
    final accent = Color(s.accentColorArgb);
    final isRtl = s.isRtl;

    final coords = Coordinates(s.latitude, s.longitude);
    final params = store.buildParams();
    final today = PrayerTimes.today(coords, params);
    final tomorrowDate = _now.add(const Duration(days: 1));
    final tomorrow = PrayerTimes(
      coords,
      DateComponents(tomorrowDate.year, tomorrowDate.month, tomorrowDate.day),
      params,
    );

    // Manual prayer times override
    List<NamedPrayerTime> prayers = flattenPrayers(today);
    if (s.useManualPrayerTimes) {
      prayers = prayers.map((p) {
        final manual = s.manualPrayerTimes[p.id];
        if (manual == null) return p;
        final parts = manual.split(':');
        if (parts.length != 2) return p;
        final h = int.tryParse(parts[0]) ?? p.time.hour;
        final m = int.tryParse(parts[1]) ?? p.time.minute;
        final t = DateTime(_now.year, _now.month, _now.day, h, m);
        return NamedPrayerTime(id: p.id, labelAr: p.labelAr, time: t, isDayPortion: p.isDayPortion);
      }).toList();
    }

    final next = computeNextPrayer(today, tomorrow, _now);
    bool rowIsNext(NamedPrayerTime p) {
      if (next == null || p.id != next.id) return false;
      return p.time.difference(next.at).inSeconds.abs() < 120;
    }

    return Directionality(
      textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/mosque_bg.png',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF0B1220), Color(0xFF1A2744)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.black.withValues(alpha: 0.50),
                  Colors.black.withValues(alpha: 0.78),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── Header ──
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => showCitySheet(context),
                        icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white),
                      ),
                      Expanded(
                        child: InkWell(
                          onTap: () => showCitySheet(context),
                          borderRadius: BorderRadius.circular(12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.location_on_rounded, color: accent, size: 18),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  s.localCityLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
                        ),
                        icon: const Icon(Icons.settings_outlined, color: Colors.white),
                      ),
                    ],
                  ),

                  // ── Clock ──
                  Text(
                    formatTimeLocale(_now, s.timeFormat, s.languageCode),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 48,
                      fontWeight: FontWeight.w300,
                      letterSpacing: 1,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),

                  // ── Dates ──
                  if (s.calendarDisplay == CalendarDisplay.hijri) ...[
                    Text(
                      formatHijriHeader(_now, langCode: s.languageCode),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.88), fontSize: 14),
                    ),
                    Text(
                      formatGregorianDate(_now, s.languageCode),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.55), fontSize: 12),
                    ),
                  ] else ...[
                    Text(
                      formatGregorianDate(_now, s.languageCode),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.88), fontSize: 14),
                    ),
                    Text(
                      formatHijriHeader(_now, langCode: s.languageCode),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.55), fontSize: 12),
                    ),
                  ],

                  const SizedBox(height: 16),

                  // ── Sunrise / Sunset cards ──
                  Row(
                    children: [
                      Expanded(
                        child: GlassCard(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Icon(Icons.wb_twilight_rounded, color: accent),
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(s.tr('sunrise_lbl'),
                                      style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12)),
                                  Text(
                                    formatTimeLocale(today.sunrise, s.timeFormat, s.languageCode),
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GlassCard(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Icon(Icons.nights_stay_outlined, color: accent),
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(s.tr('sunset_lbl'),
                                      style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12)),
                                  Text(
                                    formatTimeLocale(today.maghrib, s.timeFormat, s.languageCode),
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // ── Next Prayer Card ──
                  if (next != null)
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        gradient: LinearGradient(
                          colors: [const Color(0xFF0F3D2E), accent],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: accent.withValues(alpha: 0.35),
                            blurRadius: 22,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.tr('next_prayer'),
                                  style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 13),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  s.tr(next.id),
                                  style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  formatDurationCountdown(next.at.difference(_now)),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    letterSpacing: 2,
                                    fontFeatures: [FontFeature.tabularFigures()],
                                  ),
                                ),
                                const SizedBox(height: 12),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: next.progress.clamp(0.0, 1.0),
                                    minHeight: 5,
                                    backgroundColor: Colors.white24,
                                    valueColor: const AlwaysStoppedAnimation(Color(0xFFFFD54F)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(Icons.mosque_outlined, size: 52, color: const Color(0xFFFFD54F).withValues(alpha: 0.9)),
                        ],
                      ),
                    ),

                  const SizedBox(height: 16),

                  // ── Prayer Rows (no sunrise) ──
                  GlassCard(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      children: [
                        for (final p in prayers)
                          _PrayerRow(
                            prayer: p,
                            prayerLabel: s.tr(p.id),
                            timeLabel: formatTimeLocale(p.time, s.timeFormat, s.languageCode),
                            accent: accent,
                            highlighted: rowIsNext(p),
                            notifyOn: s.prayerNotifications[p.id] ?? false,
                            onBell: () async {
                              final m = Map<String, bool>.from(s.prayerNotifications);
                              m[p.id] = !(m[p.id] ?? false);
                              await store.save(s.copyWith(prayerNotifications: m));
                            },
                            onPreviewAdhan: () => AdhanAudio.instance.playAdhan(
                              s.adhanVoice,
                              customPath: s.customAdhanPath,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrayerRow extends StatelessWidget {
  const _PrayerRow({
    required this.prayer,
    required this.prayerLabel,
    required this.timeLabel,
    required this.accent,
    required this.highlighted,
    required this.notifyOn,
    required this.onBell,
    required this.onPreviewAdhan,
  });

  final NamedPrayerTime prayer;
  final String prayerLabel;
  final String timeLabel;
  final Color accent;
  final bool highlighted;
  final bool notifyOn;
  final VoidCallback onBell;
  final VoidCallback onPreviewAdhan;

  @override
  Widget build(BuildContext context) {
    final icon = prayer.isDayPortion ? Icons.wb_sunny_outlined : Icons.nightlight_round;
    return InkWell(
      onLongPress: onPreviewAdhan,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border(
            right: BorderSide(color: highlighted ? accent : Colors.transparent, width: 3),
          ),
          color: highlighted ? accent.withValues(alpha: 0.14) : Colors.transparent,
        ),
        child: Row(
          children: [
            Icon(icon, color: highlighted ? accent : Colors.white54, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                prayerLabel,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: highlighted ? FontWeight.w800 : FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ),
            Text(
              timeLabel,
              style: TextStyle(color: highlighted ? accent : Colors.white.withValues(alpha: 0.85)),
            ),
            IconButton(
              onPressed: onBell,
              icon: Icon(
                notifyOn ? Icons.notifications_active_rounded : Icons.notifications_off_outlined,
                color: notifyOn ? accent : Colors.white38,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

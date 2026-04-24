import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/location_service.dart';
import '../services/settings_store.dart';

typedef _City = ({
  String ar,
  String en,
  String fr,
  double lat,
  double lon,
  String tz,
});

const _cities = <_City>[
  (ar: 'مكة المكرمة، السعودية', en: 'Mecca, Saudi Arabia', fr: 'La Mecque, Arabie Saoudite', lat: 21.4225241, lon: 39.8261819, tz: 'Asia/Riyadh'),
  (ar: 'المدينة المنورة، السعودية', en: 'Medina, Saudi Arabia', fr: 'Médine, Arabie Saoudite', lat: 24.5246542, lon: 39.5691841, tz: 'Asia/Riyadh'),
  (ar: 'الرياض، السعودية', en: 'Riyadh, Saudi Arabia', fr: 'Riyad, Arabie Saoudite', lat: 24.7135517, lon: 46.6752957, tz: 'Asia/Riyadh'),
  (ar: 'جدة، السعودية', en: 'Jeddah, Saudi Arabia', fr: 'Djeddah, Arabie Saoudite', lat: 21.485811, lon: 39.192505, tz: 'Asia/Riyadh'),
  (ar: 'الكويت', en: 'Kuwait City, Kuwait', fr: 'Koweït, Koweït', lat: 29.3759, lon: 47.9774, tz: 'Asia/Kuwait'),
  (ar: 'دبي، الإمارات', en: 'Dubai, UAE', fr: 'Dubaï, EAU', lat: 25.2048, lon: 55.2708, tz: 'Asia/Dubai'),
  (ar: 'أبوظبي، الإمارات', en: 'Abu Dhabi, UAE', fr: 'Abu Dhabi, EAU', lat: 24.4539, lon: 54.3773, tz: 'Asia/Dubai'),
  (ar: 'بغداد، العراق', en: 'Baghdad, Iraq', fr: 'Bagdad, Irak', lat: 33.3152, lon: 44.3661, tz: 'Asia/Baghdad'),
  (ar: 'القاهرة، مصر', en: 'Cairo, Egypt', fr: 'Le Caire, Égypte', lat: 30.0444196, lon: 31.2357116, tz: 'Africa/Cairo'),
  (ar: 'الخرطوم، السودان', en: 'Khartoum, Sudan', fr: 'Khartoum, Soudan', lat: 15.5007, lon: 32.5599, tz: 'Africa/Khartoum'),
  (ar: 'الدار البيضاء، المغرب', en: 'Casablanca, Morocco', fr: 'Casablanca, Maroc', lat: 33.5731104, lon: -7.5898434, tz: 'Africa/Casablanca'),
  (ar: 'الجزائر العاصمة', en: 'Algiers, Algeria', fr: 'Alger, Algérie', lat: 36.7372, lon: 3.0869, tz: 'Africa/Algiers'),
  (ar: 'تونس العاصمة', en: 'Tunis, Tunisia', fr: 'Tunis, Tunisie', lat: 36.8190, lon: 10.1658, tz: 'Africa/Tunis'),
  (ar: 'طرابلس، ليبيا', en: 'Tripoli, Libya', fr: 'Tripoli, Libye', lat: 32.9022, lon: 13.1809, tz: 'Africa/Tripoli'),
  (ar: 'إسطنبول، تركيا', en: 'Istanbul, Turkey', fr: 'Istanbul, Turquie', lat: 41.0082376, lon: 28.9783589, tz: 'Europe/Istanbul'),
  (ar: 'لندن، المملكة المتحدة', en: 'London, UK', fr: 'Londres, Royaume-Uni', lat: 51.5073509, lon: -0.1277583, tz: 'Europe/London'),
  (ar: 'باريس، فرنسا', en: 'Paris, France', fr: 'Paris, France', lat: 48.856614, lon: 2.3522219, tz: 'Europe/Paris'),
  (ar: 'برلين، ألمانيا', en: 'Berlin, Germany', fr: 'Berlin, Allemagne', lat: 52.5200, lon: 13.4050, tz: 'Europe/Berlin'),
  (ar: 'كوالالمبور، ماليزيا', en: 'Kuala Lumpur, Malaysia', fr: 'Kuala Lumpur, Malaisie', lat: 3.1412, lon: 101.6865, tz: 'Asia/Kuala_Lumpur'),
  (ar: 'جاكرتا، إندونيسيا', en: 'Jakarta, Indonesia', fr: 'Jakarta, Indonésie', lat: -6.2088, lon: 106.8456, tz: 'Asia/Jakarta'),
  (ar: 'كراتشي، باكستان', en: 'Karachi, Pakistan', fr: 'Karachi, Pakistan', lat: 24.8607, lon: 67.0011, tz: 'Asia/Karachi'),
  (ar: 'نيويورك، الولايات المتحدة', en: 'New York, USA', fr: 'New York, États-Unis', lat: 40.7128, lon: -74.0060, tz: 'America/New_York'),
  (ar: 'لوس أنجلوس، الولايات المتحدة', en: 'Los Angeles, USA', fr: 'Los Angeles, États-Unis', lat: 34.0522, lon: -118.2437, tz: 'America/Los_Angeles'),
  (ar: 'تورنتو، كندا', en: 'Toronto, Canada', fr: 'Toronto, Canada', lat: 43.6532, lon: -79.3832, tz: 'America/Toronto'),
];

Future<void> showCitySheet(BuildContext context) async {
  final loc = LocationService();
  final store = context.read<SettingsStore>();
  final lang = store.settings.languageCode;

  String cityLabel(_City c) => switch (lang) {
        'en' => c.en,
        'fr' => c.fr,
        _ => c.ar,
      };

  String searchHint() => switch (lang) {
        'en' => 'Search city name…',
        'fr' => 'Rechercher une ville…',
        _ => 'ابحث باسم المدينة…',
      };
  String gpsLabel() => switch (lang) {
        'en' => 'Auto-detect via GPS',
        'fr' => 'Détecter via GPS',
        _ => 'تحديد تلقائي بالـ GPS',
      };
  String sheetTitle() => switch (lang) {
        'en' => 'Select City',
        'fr' => 'Sélectionner la ville',
        _ => 'اختر المدينة',
      };

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF121A2B),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      final ctrl = TextEditingController();
      return StatefulBuilder(
        builder: (ctx, setState) {
          var filtered = _cities.toList();
          void filter(String q) {
            setState(() {
              final lq = q.toLowerCase();
              filtered = _cities
                  .where((c) =>
                      c.ar.contains(q) ||
                      c.en.toLowerCase().contains(lq) ||
                      c.fr.toLowerCase().contains(lq))
                  .toList();
            });
          }

          return Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 16,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  sheetTitle(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(ctx).colorScheme.primary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: ctrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: searchHint(),
                    hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.4)),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.06),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  textInputAction: TextInputAction.search,
                  onChanged: filter,
                  onSubmitted: (q) async {
                    if (q.trim().isEmpty) return;
                    final r = await loc.geocodeCity(q);
                    if (r == null || !ctx.mounted) return;
                    await store.save(
                      store.settings.copyWith(
                        cityLabel: r.label,
                        cityLabels: {},
                        timezoneId: r.timezoneId,
                        latitude: r.coords.latitude,
                        longitude: r.coords.longitude,
                        useAutoLocation: false,
                      ),
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 380,
                  child: ListView.builder(
                    itemCount: filtered.length + 1,
                    itemBuilder: (_, i) {
                      if (i == 0) {
                        return ListTile(
                          leading: const Icon(Icons.my_location, color: Colors.white70),
                          title: Text(gpsLabel(), style: const TextStyle(color: Colors.white)),
                          onTap: () async {
                            final r = await loc.resolveAuto();
                            if (!ctx.mounted) return;
                            if (r == null) {
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                SnackBar(content: Text(store.settings.tr('location_error'))),
                              );
                              return;
                            }
                            await store.save(
                              store.settings.copyWith(
                                cityLabel: r.label,
                                cityLabels: {},
                                timezoneId: r.timezoneId,
                                latitude: r.coords.latitude,
                                longitude: r.coords.longitude,
                                useAutoLocation: true,
                              ),
                            );
                            if (ctx.mounted) Navigator.pop(ctx);
                          },
                        );
                      }
                      final c = filtered[i - 1];
                      return ListTile(
                        title: Text(cityLabel(c), style: const TextStyle(color: Colors.white)),
                        onTap: () async {
                          await store.save(
                            store.settings.copyWith(
                              cityLabel: c.ar,
                              cityLabels: {'ar': c.ar, 'en': c.en, 'fr': c.fr},
                              timezoneId: c.tz,
                              latitude: c.lat,
                              longitude: c.lon,
                              useAutoLocation: false,
                            ),
                          );
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

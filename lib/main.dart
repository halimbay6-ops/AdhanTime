import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'services/dua_scheduler.dart';
import 'services/notification_service.dart';
import 'services/settings_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  await NotificationService.instance.init();
  await NotificationService.instance.requestPermission();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SettingsStore(prefs)..load(),
        ),
        Provider(
          create: (_) => DuaScheduler(prefs),
        ),
      ],
      child: const AdhanApp(),
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'screens/main_shell.dart';
import 'services/settings_store.dart';
import 'theme/app_theme.dart';

class AdhanApp extends StatelessWidget {
  const AdhanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsStore>(
      builder: (context, store, _) {
        final lang = store.settings.languageCode;
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'AdhanTime',
          theme: AppTheme.fromSettings(store.settings),
          locale: Locale(lang),
          supportedLocales: const [Locale('ar'), Locale('en'), Locale('fr')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, child) => Directionality(
            textDirection: lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
            child: child!,
          ),
          home: const MainShell(),
        );
      },
    );
  }
}

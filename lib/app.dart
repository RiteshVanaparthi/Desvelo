import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'features/splash/splash_screen.dart';
import 'providers/settings_provider.dart';

class DesveloApp extends StatelessWidget {
  const DesveloApp({super.key});
  @override
  Widget build(BuildContext context) => Consumer<SettingsProvider>(builder: (context, settings, _) => MaterialApp(
        title: 'DESVELO — where the stars meet the strings',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: settings.themeMode,
        home: const SplashScreen(),
      ));
}

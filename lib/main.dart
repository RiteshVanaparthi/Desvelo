import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'providers/auth_provider.dart';
import 'providers/catalog_provider.dart';
import 'providers/library_provider.dart';
import 'providers/player_provider.dart';
import 'providers/search_provider.dart';
import 'providers/settings_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = SharedPreferencesAsync();

  final auth = AuthProvider(preferences);
  final library = LibraryProvider(preferences);
  final settings = SettingsProvider(preferences);
  final player = PlayerProvider();

  await Future.wait([auth.restore(), library.load(), settings.load(), player.initialize()]);
  player.onTrackStarted = (track) => library.recordPlayed(track.id);
  player.onListenedSecond = library.recordListeningSecond;

  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthProvider>.value(value: auth),
      ChangeNotifierProvider<LibraryProvider>.value(value: library),
      ChangeNotifierProvider<SettingsProvider>.value(value: settings),
      ChangeNotifierProvider<PlayerProvider>.value(value: player),
      ChangeNotifierProvider<CatalogProvider>(create: (_) => CatalogProvider()),
      ChangeNotifierProvider<SearchProvider>(create: (_) => SearchProvider()),
    ],
    child: const DesveloApp(),
  ));
}

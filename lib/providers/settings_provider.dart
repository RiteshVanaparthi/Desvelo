import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._prefs);
  final SharedPreferencesAsync _prefs;

  ThemeMode _themeMode = ThemeMode.dark;
  String _audioQuality = 'High';
  String _equalizerPreset = 'Flat';
  bool _crossfadeEnabled = false;
  bool _onboardingComplete = false;
  List<String> _preferredGenres = [];
  List<String> _preferredArtists = [];
  Timer? _sleepTimer;
  DateTime? _sleepEndsAt;

  ThemeMode get themeMode => _themeMode;
  String get audioQuality => _audioQuality;
  String get equalizerPreset => _equalizerPreset;
  bool get crossfadeEnabled => _crossfadeEnabled;
  bool get onboardingComplete => _onboardingComplete;
  List<String> get preferredGenres => List.unmodifiable(_preferredGenres);
  List<String> get preferredArtists => List.unmodifiable(_preferredArtists);
  DateTime? get sleepEndsAt => _sleepEndsAt;

  Future<void> load() async {
    final theme = await _prefs.getString('desvelo.settings.theme');
    _themeMode = theme == 'light' ? ThemeMode.light : ThemeMode.dark;
    _audioQuality = await _prefs.getString('desvelo.settings.quality') ?? 'High';
    _equalizerPreset = await _prefs.getString('desvelo.settings.eq') ?? 'Flat';
    _crossfadeEnabled = await _prefs.getBool('desvelo.settings.crossfade') ?? false;
    _onboardingComplete = await _prefs.getBool('desvelo.settings.onboarding') ?? false;
    _preferredGenres = await _prefs.getStringList('desvelo.settings.genres') ?? [];
    _preferredArtists = await _prefs.getStringList('desvelo.settings.artists') ?? [];
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode value) async {
    _themeMode = value;
    await _prefs.setString('desvelo.settings.theme', value == ThemeMode.light ? 'light' : 'dark');
    notifyListeners();
  }

  Future<void> setAudioQuality(String value) async {
    _audioQuality = value;
    await _prefs.setString('desvelo.settings.quality', value);
    notifyListeners();
  }

  Future<void> setEqualizerPreset(String value) async {
    _equalizerPreset = value;
    await _prefs.setString('desvelo.settings.eq', value);
    notifyListeners();
  }

  Future<void> setCrossfadeEnabled(bool value) async {
    _crossfadeEnabled = value;
    await _prefs.setBool('desvelo.settings.crossfade', value);
    notifyListeners();
  }

  Future<void> saveTaste(List<String> genres, List<String> artists) async {
    _preferredGenres = List.of(genres);
    _preferredArtists = List.of(artists);
    await _prefs.setStringList('desvelo.settings.genres', _preferredGenres);
    await _prefs.setStringList('desvelo.settings.artists', _preferredArtists);
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    _onboardingComplete = true;
    await _prefs.setBool('desvelo.settings.onboarding', true);
    notifyListeners();
  }

  void startSleepTimer(Duration duration, VoidCallback onComplete) {
    _sleepTimer?.cancel();
    _sleepEndsAt = DateTime.now().add(duration);
    _sleepTimer = Timer(duration, () {
      _sleepTimer = null;
      _sleepEndsAt = null;
      onComplete();
      notifyListeners();
    });
    notifyListeners();
  }

  void cancelSleepTimer() {
    _sleepTimer?.cancel();
    _sleepTimer = null;
    _sleepEndsAt = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _sleepTimer?.cancel();
    super.dispose();
  }
}

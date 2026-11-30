import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../providers/player_provider.dart';
import '../../providers/settings_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Settings'), backgroundColor: Colors.transparent),
        body: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 34), children: [
          const _Label('APPEARANCE'),
          Consumer<SettingsProvider>(builder: (context, settings, _) => Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Theme', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            SegmentedButton<ThemeMode>(segments: const [ButtonSegment(value: ThemeMode.dark, label: Text('Dark'), icon: Icon(Icons.dark_mode_outlined)), ButtonSegment(value: ThemeMode.light, label: Text('Light'), icon: Icon(Icons.light_mode_outlined))], selected: {settings.themeMode}, onSelectionChanged: (values) => settings.setThemeMode(values.first)),
          ]))),
          const SizedBox(height: 26),
          const _Label('PLAYBACK'),
          Consumer<SettingsProvider>(builder: (context, settings, _) => Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Audio quality preference', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 5),
            const Text('Stored locally for this demo. Bundled sample audio remains the same lossless WAV source.', style: TextStyle(color: AppColors.muted, fontSize: 11, height: 1.45)),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(initialValue: settings.audioQuality, decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 10)), items: const [DropdownMenuItem(value: 'Standard', child: Text('Standard')), DropdownMenuItem(value: 'High', child: Text('High')), DropdownMenuItem(value: 'Very high', child: Text('Very high'))], onChanged: (v) { if (v != null) settings.setAudioQuality(v); }),
            const Divider(height: 28),
            const Text('Equalizer preset', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 5),
            const Text('Preset selection is saved, but DSP equalization is not applied by the Web audio pipeline.', style: TextStyle(color: AppColors.muted, fontSize: 11, height: 1.45)),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: ['Flat', 'Bass Boost', 'Classical', 'Rock', 'Pop', 'Jazz', 'Vocal'].map((preset) => ChoiceChip(label: Text(preset), selected: settings.equalizerPreset == preset, onSelected: (_) => settings.setEqualizerPreset(preset), selectedColor: AppColors.accent.withValues(alpha: .25), side: BorderSide(color: settings.equalizerPreset == preset ? AppColors.accent : AppColors.border))).toList()),
            const Divider(height: 28),
            SwitchListTile.adaptive(contentPadding: EdgeInsets.zero, value: settings.crossfadeEnabled, onChanged: settings.setCrossfadeEnabled, title: const Text('Crossfade preference', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)), subtitle: const Text('Saved preference only; crossfade is not active in this Web demo.', style: TextStyle(color: AppColors.muted, fontSize: 10.5))),
          ]))),
          const SizedBox(height: 26),
          const _Label('SLEEP TIMER'),
          Consumer2<SettingsProvider, PlayerProvider>(builder: (context, settings, player, _) => Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [const Icon(Icons.bedtime_outlined, color: AppColors.accent), const SizedBox(width: 10), const Expanded(child: Text('Stop playback after', style: TextStyle(fontWeight: FontWeight.w800))), if (settings.sleepEndsAt != null) Text('Ends ${TimeOfDay.fromDateTime(settings.sleepEndsAt!).format(context)}', style: const TextStyle(color: AppColors.mint, fontSize: 10, fontWeight: FontWeight.w700))]),
            const SizedBox(height: 13),
            Wrap(spacing: 8, runSpacing: 8, children: [5, 10, 15, 30, 45, 60].map((minutes) => ActionChip(label: Text('$minutes min'), onPressed: () => settings.startSleepTimer(Duration(minutes: minutes), () { player.pauseForSleepTimer(); }), side: const BorderSide(color: AppColors.border))).toList()),
            if (settings.sleepEndsAt != null) Align(alignment: Alignment.centerRight, child: TextButton(onPressed: settings.cancelSleepTimer, child: const Text('Cancel timer'))),
            const SizedBox(height: 4),
            const Text('The timer pauses the audio player when it expires. Keep this tab open for the timer to run.', style: TextStyle(color: AppColors.muted, fontSize: 10.5, height: 1.4)),
          ]))),
          const SizedBox(height: 26),
          const _Label('ABOUT'),
          Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('DESVELO  •  v1.0.0', style: TextStyle(fontWeight: FontWeight.w900)), SizedBox(height: 6), Text('where the stars meet the strings', style: TextStyle(color: AppColors.muted, fontSize: 11)), SizedBox(height: 12), Text('An academic Flutter music-player demonstration. All bundled audio and artwork are original project assets.', style: TextStyle(color: AppColors.muted, fontSize: 11, height: 1.5))])),
        ]),
      );
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(text, style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w900, fontSize: 9, letterSpacing: 2)));
}

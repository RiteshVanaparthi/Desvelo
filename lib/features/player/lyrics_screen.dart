import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/widgets/artwork.dart';
import '../../models/track.dart';

class LyricsScreen extends StatelessWidget {
  const LyricsScreen({super.key, required this.track});
  final Track track;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Lyrics'), backgroundColor: Colors.transparent),
        body: SafeArea(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 620), child: Padding(padding: const EdgeInsets.all(24), child: Column(children: [
          Artwork(path: track.artwork, size: 180, radius: 22),
          const SizedBox(height: 18),
          Text(track.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 5),
          Text(track.artist, style: const TextStyle(color: AppColors.muted)),
          const SizedBox(height: 40),
          const Icon(Icons.graphic_eq_rounded, size: 54, color: AppColors.accent),
          const SizedBox(height: 22),
          Text('Let the instrumental speak.', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          const Text('This original DESVELO demo is an instrumental composition. No lyrics or timestamped lyric data are available for this track.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted, height: 1.6, fontSize: 12.5)),
          const SizedBox(height: 22),
          Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)), child: const Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.info_outline_rounded, size: 16, color: AppColors.muted), SizedBox(width: 8), Text('Synchronized lyrics unavailable', style: TextStyle(color: AppColors.muted, fontSize: 10.5))])),
        ]))))),
      );
}

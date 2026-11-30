import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/player/full_player_screen.dart';
import '../../providers/player_provider.dart';
import '../constants/app_constants.dart';
import 'animated_visualizer.dart';
import 'artwork.dart';

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key, this.compact = false});
  final bool compact;

  @override
  Widget build(BuildContext context) => Consumer<PlayerProvider>(builder: (context, player, _) {
        final track = player.currentTrack;
        if (track == null) return const SizedBox.shrink();
        final progress = player.duration.inMilliseconds == 0 ? 0.0 : (player.position.inMilliseconds / player.duration.inMilliseconds).clamp(0.0, 1.0).toDouble();
        return Container(
          height: compact ? 66 : 78,
          margin: compact ? EdgeInsets.zero : const EdgeInsets.fromLTRB(12, 0, 12, 12),
          decoration: BoxDecoration(
            color: AppColors.surfaceHigh,
            borderRadius: BorderRadius.circular(compact ? 0 : AppRadius.lg),
            border: Border.all(color: AppColors.border),
            boxShadow: compact ? const [] : [BoxShadow(color: Colors.black.withValues(alpha: .26), blurRadius: 25, offset: const Offset(0, 8))],
          ),
          child: Stack(children: [
            Positioned(left: 0, right: 0, top: 0, child: LinearProgressIndicator(value: progress, minHeight: 2, backgroundColor: Colors.transparent, color: AppColors.accent)),
            Row(children: [
              const SizedBox(width: 10),
              GestureDetector(onTap: () => _openPlayer(context), child: Artwork(path: track.artwork, size: compact ? 44 : 50, radius: 10)),
              const SizedBox(width: 12),
              Expanded(child: GestureDetector(onTap: () => _openPlayer(context), child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                const SizedBox(height: 3),
                Text(track.artist, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.muted, fontSize: 10.5)),
              ]))),
              if (!compact) AnimatedVisualizer(active: player.isPlaying, height: 19),
              IconButton(tooltip: player.isPlaying ? 'Pause' : 'Play', onPressed: player.togglePlayPause, icon: Icon(player.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 25)),
              if (!compact) IconButton(tooltip: 'Next track', onPressed: player.next, icon: const Icon(Icons.skip_next_rounded, size: 25)),
              const SizedBox(width: 6),
            ]),
          ]),
        );
      });

  void _openPlayer(BuildContext context) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FullPlayerScreen()));
}

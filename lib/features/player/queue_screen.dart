import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/widgets/artwork.dart';
import '../../providers/player_provider.dart';
import '../../services/catalog_service.dart';

class QueueScreen extends StatelessWidget {
  const QueueScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Your queue'), backgroundColor: Colors.transparent, actions: [IconButton(tooltip: 'Shuffle upcoming tracks', onPressed: () => context.read<PlayerProvider>().shuffleUpcoming(), icon: const Icon(Icons.shuffle_rounded)), TextButton(onPressed: () => context.read<PlayerProvider>().clearQueue(), child: const Text('Clear all')), const SizedBox(width: 8)]),
        body: Consumer<PlayerProvider>(builder: (context, player, _) {
          if (player.queue.isEmpty) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [const Icon(Icons.queue_music_rounded, size: 54, color: AppColors.muted), const SizedBox(height: 16), const Text('The queue is clear', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)), const SizedBox(height: 7), const Text('Add a track from the catalogue to keep listening.', style: TextStyle(color: AppColors.muted, fontSize: 12)), const SizedBox(height: 16), FilledButton.icon(onPressed: () => _openCatalogue(context), icon: const Icon(Icons.add_rounded), label: const Text('Add tracks'))]));
          final current = player.currentTrack;
          return Column(children: [
            if (current != null) Padding(padding: const EdgeInsets.fromLTRB(18, 12, 18, 18), child: Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.accent.withValues(alpha: .4))), child: Row(children: [Artwork(path: current.artwork, size: 54, radius: 10), const SizedBox(width: 13), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('NOW PLAYING', style: TextStyle(color: AppColors.accent, letterSpacing: 1.4, fontSize: 9, fontWeight: FontWeight.w900)), const SizedBox(height: 4), Text(current.title, style: const TextStyle(fontWeight: FontWeight.w900)), Text(current.artist, style: const TextStyle(color: AppColors.muted, fontSize: 11))])), IconButton(onPressed: player.togglePlayPause, icon: Icon(player.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, color: AppColors.accent, size: 28))]))),
            Padding(padding: const EdgeInsets.fromLTRB(22, 0, 22, 10), child: Row(children: [const Expanded(child: Text('UP NEXT', style: TextStyle(color: AppColors.muted, letterSpacing: 1.8, fontSize: 10, fontWeight: FontWeight.w900))), Text('${player.queue.length} tracks', style: const TextStyle(color: AppColors.muted, fontSize: 11)), const SizedBox(width: 12), IconButton(tooltip: 'Add tracks', onPressed: () => _openCatalogue(context), icon: const Icon(Icons.add_rounded))])),
            Expanded(child: ReorderableListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
              itemCount: player.queue.length,
              onReorderItem: player.reorderQueue,
              itemBuilder: (context, index) {
                final track = player.queue[index]; final active = index == player.currentIndex;
                return ListTile(
                  key: ValueKey('queue_${track.id}_$index'),
                  leading: Row(mainAxisSize: MainAxisSize.min, children: [SizedBox(width: 24, child: active ? const Icon(Icons.equalizer_rounded, color: AppColors.accent, size: 17) : Text('${index + 1}'.padLeft(2, '0'), style: const TextStyle(color: AppColors.muted, fontSize: 11))), const SizedBox(width: 7), Artwork(path: track.artwork, size: 44, radius: 9)]),
                  title: Text(track.title, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: active ? AppColors.accent : AppColors.text)),
                  subtitle: Text(track.artist, style: const TextStyle(color: AppColors.muted, fontSize: 10.5)),
                  onTap: () => player.playIndex(index),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [IconButton(tooltip: 'Remove from queue', onPressed: active ? null : () => player.removeQueueItem(index), icon: const Icon(Icons.close_rounded, color: AppColors.muted, size: 18)), const Icon(Icons.drag_handle_rounded, color: AppColors.muted, size: 19)]),
                );
              },
            )),
          ]);
        }),
      );

  void _openCatalogue(BuildContext context) {
    showModalBottomSheet<void>(context: context, isScrollControlled: true, showDragHandle: true, backgroundColor: AppColors.surface, builder: (sheetContext) => SafeArea(child: SizedBox(height: MediaQuery.sizeOf(context).height * .75, child: Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 14), child: Text('Add to queue', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900))),
      Expanded(child: ListView.builder(itemCount: CatalogService.tracks.length, itemBuilder: (context, index) {
        final track = CatalogService.tracks[index];
        return ListTile(leading: Artwork(path: track.artwork, size: 42, radius: 9), title: Text(track.title), subtitle: Text(track.artist, style: const TextStyle(color: AppColors.muted)), trailing: const Icon(Icons.add_rounded, color: AppColors.accent), onTap: () { context.read<PlayerProvider>().addToQueue(track); Navigator.pop(sheetContext); });
      })),
    ]))));
  }
}

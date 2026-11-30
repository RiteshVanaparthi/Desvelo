import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/widgets/artwork.dart';
import '../../core/widgets/section_header.dart';
import '../../core/utils/formatters.dart';
import '../../models/playlist.dart';
import '../../models/track.dart';
import '../../providers/library_provider.dart';
import '../../providers/player_provider.dart';
import '../../services/catalog_service.dart';

class PlaylistDetailScreen extends StatelessWidget {
  const PlaylistDetailScreen({super.key, required this.playlistId, this.initialPlaylist});
  final String playlistId;
  final Playlist? initialPlaylist;

  @override
  Widget build(BuildContext context) => Consumer<LibraryProvider>(builder: (context, library, _) {
        final playlist = library.playlistById(playlistId) ?? initialPlaylist;
        if (playlist == null) return const Scaffold(body: Center(child: Text('Playlist not found')));
        final tracks = playlist.trackIds.map(CatalogService.trackById).whereType<Track>().toList();
        final isCustom = library.playlistById(playlistId) != null;
        final duration = tracks.fold<Duration>(Duration.zero, (sum, track) => sum + track.duration);
        return Scaffold(
          appBar: AppBar(title: const Text('Playlist'), backgroundColor: Colors.transparent, actions: [
            if (isCustom) PopupMenuButton<String>(onSelected: (v) => _playlistAction(context, v, playlist), itemBuilder: (_) => const [PopupMenuItem(value: 'edit', child: Text('Edit details')), PopupMenuItem(value: 'delete', child: Text('Delete playlist'))]),
            IconButton(tooltip: 'Copy playlist info', onPressed: () => _copy(context, playlist), icon: const Icon(Icons.ios_share_rounded)),
          ]),
          body: CustomScrollView(slivers: [
            SliverPadding(padding: const EdgeInsets.fromLTRB(24, 8, 24, 0), sliver: SliverToBoxAdapter(child: LayoutBuilder(builder: (context, constraints) {
              final wide = constraints.maxWidth > 650;
              return Flex(direction: wide ? Axis.horizontal : Axis.vertical, crossAxisAlignment: wide ? CrossAxisAlignment.end : CrossAxisAlignment.start, children: [
                Artwork(path: playlist.coverArt, size: wide ? 228 : constraints.maxWidth * .70, radius: 20),
                SizedBox(width: wide ? 26 : 0, height: wide ? 0 : 22),
                wide ? Expanded(child: _playlistInfo(context, playlist, tracks, duration, isCustom)) : _playlistInfo(context, playlist, tracks, duration, isCustom),
              ]);
            }))),
            SliverPadding(padding: const EdgeInsets.fromLTRB(24, 28, 24, 10), sliver: SliverToBoxAdapter(child: Row(children: [const Expanded(child: SectionHeader(title: 'Tracks in this mix')), if (isCustom) TextButton.icon(onPressed: () => _addTracks(context, playlist), icon: const Icon(Icons.add_rounded), label: const Text('Add songs'))]))),
            if (tracks.isEmpty)
              const SliverFillRemaining(hasScrollBody: false, child: Center(child: Text('This playlist is waiting for its first track.', style: TextStyle(color: AppColors.muted))))
            else
              SliverPadding(padding: const EdgeInsets.symmetric(horizontal: 14), sliver: SliverToBoxAdapter(child: SizedBox(height: tracks.length * 72.0, child: ReorderableListView.builder(
                physics: const NeverScrollableScrollPhysics(),
                itemCount: tracks.length,
                onReorderItem: (oldIndex, newIndex) { if (isCustom) library.reorderPlaylistTrack(playlistId, oldIndex, newIndex); },
                itemBuilder: (context, index) {
                  final track = tracks[index];
                  return ListTile(
                    key: ValueKey('${playlist.id}_${track.id}'),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                    leading: Row(mainAxisSize: MainAxisSize.min, children: [Text('${index + 1}'.padLeft(2, '0'), style: const TextStyle(color: AppColors.muted, fontSize: 11)), const SizedBox(width: 12), Artwork(path: track.artwork, size: 42, radius: 9)]),
                    title: Text(track.title, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                    subtitle: Text('${track.artist} • ${track.durationLabel}', style: const TextStyle(color: AppColors.muted, fontSize: 10.5)),
                    onTap: () => context.read<PlayerProvider>().playTrack(track, collection: tracks),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      if (isCustom) IconButton(tooltip: 'Remove from playlist', onPressed: () => library.removeTrackFromPlaylist(playlistId, track.id), icon: const Icon(Icons.remove_circle_outline_rounded, color: AppColors.muted, size: 19)),
                      if (isCustom) const Icon(Icons.drag_handle_rounded, color: AppColors.muted, size: 19),
                    ]),
                  );
                },
              )))),
            const SliverToBoxAdapter(child: SizedBox(height: 40)),
          ]),
        );
      });

  Widget _playlistInfo(BuildContext context, Playlist playlist, List<Track> tracks, Duration duration, bool isCustom) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(isCustom ? 'YOUR PLAYLIST' : 'DESVELO COLLECTION', style: const TextStyle(color: AppColors.accent, fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        Text(playlist.name, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -1)),
        if (playlist.description.isNotEmpty) ...[const SizedBox(height: 7), Text(playlist.description, style: const TextStyle(color: AppColors.muted, fontSize: 12, height: 1.5))],
        const SizedBox(height: 10),
        Text('${tracks.length} tracks  •  ${formatDuration(duration)}  •  ${isCustom ? 'Created by you' : 'DESVELO editorial'}', style: const TextStyle(color: AppColors.muted, fontSize: 11)),
        const SizedBox(height: 17),
        Wrap(spacing: 9, runSpacing: 9, children: [
          FilledButton.icon(onPressed: tracks.isEmpty ? null : () => context.read<PlayerProvider>().playTrack(tracks.first, collection: tracks), icon: const Icon(Icons.play_arrow_rounded), label: const Text('Play all')),
          OutlinedButton.icon(onPressed: tracks.isEmpty ? null : () { final shuffled = List<Track>.of(tracks)..shuffle(); context.read<PlayerProvider>().playTrack(shuffled.first, collection: shuffled); }, icon: const Icon(Icons.shuffle_rounded), label: const Text('Shuffle')),
          if (!isCustom) OutlinedButton.icon(onPressed: () {
            final copy = context.read<LibraryProvider>().createPlaylist(playlist.name, description: playlist.description, coverArt: playlist.coverArt, trackIds: playlist.trackIds);
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => PlaylistDetailScreen(playlistId: copy.id)));
          }, icon: const Icon(Icons.bookmark_add_outlined), label: const Text('Save to library')),
          if (isCustom) IconButton.filledTonal(tooltip: playlist.isLiked ? 'Unlike playlist' : 'Like playlist', onPressed: () => context.read<LibraryProvider>().togglePlaylistLike(playlist.id), icon: Icon(playlist.isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded)),
        ]),
      ]);

  Future<void> _addTracks(BuildContext context, Playlist playlist) async {
    await showModalBottomSheet<void>(context: context, backgroundColor: AppColors.surface, isScrollControlled: true, showDragHandle: true, builder: (sheetContext) => SafeArea(child: SizedBox(height: MediaQuery.sizeOf(context).height * .72, child: Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 14), child: Text('Add songs to ${playlist.name}', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900))),
      Expanded(child: ListView.builder(itemCount: CatalogService.tracks.length, itemBuilder: (context, index) {
        final track = CatalogService.tracks[index]; final exists = playlist.trackIds.contains(track.id);
        return ListTile(leading: Artwork(path: track.artwork, size: 42, radius: 9), title: Text(track.title), subtitle: Text(track.artist, style: const TextStyle(color: AppColors.muted)), trailing: Icon(exists ? Icons.check_circle : Icons.add_circle_outline, color: exists ? AppColors.mint : AppColors.accent), onTap: exists ? null : () { context.read<LibraryProvider>().addTrackToPlaylist(playlist.id, track.id); Navigator.pop(sheetContext); });
      })),
    ]))));
  }

  Future<void> _playlistAction(BuildContext context, String action, Playlist playlist) async {
    if (action == 'delete') {
      final confirm = await showDialog<bool>(context: context, builder: (dialogContext) => AlertDialog(title: const Text('Delete playlist?'), content: Text('“${playlist.name}” will be removed from your library.'), actions: [TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Delete'))]));
      if (confirm == true && context.mounted) {
        context.read<LibraryProvider>().deletePlaylist(playlist.id);
        Navigator.pop(context);
      }
    } else if (action == 'edit') {
      final name = TextEditingController(text: playlist.name); final description = TextEditingController(text: playlist.description);
      final result = await showDialog<bool>(context: context, builder: (dialogContext) => AlertDialog(title: const Text('Edit playlist'), content: SizedBox(width: 360, child: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: name, decoration: const InputDecoration(labelText: 'Name')), const SizedBox(height: 12), TextField(controller: description, maxLines: 2, decoration: const InputDecoration(labelText: 'Description'))])), actions: [TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Save'))]));
      if (result == true && context.mounted && name.text.trim().isNotEmpty) context.read<LibraryProvider>().updatePlaylist(playlist.id, name: name.text, description: description.text);
      name.dispose(); description.dispose();
    }
  }

  Future<void> _copy(BuildContext context, Playlist playlist) async {
    await Clipboard.setData(ClipboardData(text: '${playlist.name} — ${playlist.description} · DESVELO'));
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Playlist details copied.')));
  }
}

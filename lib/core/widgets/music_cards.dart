import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/album.dart';
import '../../models/artist.dart';
import '../../models/playlist.dart';
import '../../models/track.dart';
import '../../providers/library_provider.dart';
import '../../providers/player_provider.dart';
import '../constants/app_constants.dart';
import 'artwork.dart';

class MusicCard extends StatelessWidget {
  const MusicCard({super.key, required this.title, required this.subtitle, required this.artwork, required this.onTap, this.onPlay, this.width = 176, this.badge, this.titleMaxLines = 1});
  final String title;
  final String subtitle;
  final String artwork;
  final VoidCallback onTap;
  final VoidCallback? onPlay;
  final double width;
  final String? badge;
  final int titleMaxLines;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          AspectRatio(
            aspectRatio: 1,
            child: Stack(fit: StackFit.expand, children: [
              Material(color: AppColors.surface, borderRadius: BorderRadius.circular(AppRadius.lg), clipBehavior: Clip.antiAlias, child: InkWell(onTap: onTap, child: Artwork(path: artwork, radius: AppRadius.lg))),
              if (badge != null)
                Positioned(left: 10, top: 10, child: Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5), decoration: BoxDecoration(color: Colors.black.withValues(alpha: .48), borderRadius: BorderRadius.circular(AppRadius.pill)), child: Text(badge!, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800)))),
              if (onPlay != null)
                Positioned(right: 10, bottom: 10, child: Material(color: AppColors.accent, shape: const CircleBorder(), elevation: 8, child: InkWell(customBorder: const CircleBorder(), onTap: onPlay, child: const SizedBox(width: 42, height: 42, child: Icon(Icons.play_arrow_rounded, color: Colors.white, size: 27))))),
            ]),
          ),
          const SizedBox(height: 10),
          Text(title, maxLines: titleMaxLines, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
          const SizedBox(height: 3),
          Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.muted, fontSize: 11.5)),
        ]),
      );
}

class AlbumCard extends StatelessWidget {
  const AlbumCard({super.key, required this.album, required this.onTap, this.onPlay});
  final Album album;
  final VoidCallback onTap;
  final VoidCallback? onPlay;
  @override
  Widget build(BuildContext context) => MusicCard(title: album.title, subtitle: '${album.artist} • ${album.releaseYear}', artwork: album.artwork, onTap: onTap, onPlay: onPlay, titleMaxLines: 2);
}

class PlaylistCard extends StatelessWidget {
  const PlaylistCard({super.key, required this.playlist, required this.onTap, this.onPlay});
  final Playlist playlist;
  final VoidCallback onTap;
  final VoidCallback? onPlay;
  @override
  Widget build(BuildContext context) => MusicCard(title: playlist.name, subtitle: '${playlist.trackIds.length} tracks', artwork: playlist.coverArt, onTap: onTap, onPlay: onPlay);
}

class ArtistCard extends StatelessWidget {
  const ArtistCard({super.key, required this.artist, required this.onTap});
  final Artist artist;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => SizedBox(
        width: 128,
        child: Column(children: [
          Material(color: AppColors.surface, shape: const CircleBorder(), clipBehavior: Clip.antiAlias, child: InkWell(onTap: onTap, customBorder: const CircleBorder(), child: SizedBox(width: 108, height: 108, child: Artwork(path: artist.artwork, radius: 100)))),
          const SizedBox(height: 10),
          Text(artist.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5)),
          const SizedBox(height: 3),
          const Text('Artist', style: TextStyle(fontSize: 11, color: AppColors.muted)),
        ]),
      );
}

class TrackTile extends StatelessWidget {
  const TrackTile({super.key, required this.track, required this.onTap, this.index, this.showLike = true, this.trailing, this.compact = false});
  final Track track;
  final VoidCallback onTap;
  final int? index;
  final bool showLike;
  final Widget? trailing;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final liked = context.select<LibraryProvider, bool>((p) => p.isTrackLiked(track.id));
    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.symmetric(horizontal: compact ? 8 : 12, vertical: compact ? 1 : 4),
      leading: Row(mainAxisSize: MainAxisSize.min, children: [
        if (index != null) SizedBox(width: 24, child: Text('${index! + 1}'.padLeft(2, '0'), style: const TextStyle(color: AppColors.muted, fontSize: 11))),
        Artwork(path: track.artwork, size: compact ? 42 : 48, radius: 10),
      ]),
      title: Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
      subtitle: Text('${track.artist} • ${track.album}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
      trailing: trailing ?? Row(mainAxisSize: MainAxisSize.min, children: [
        if (showLike) IconButton(tooltip: liked ? 'Unlike track' : 'Like track', onPressed: () => context.read<LibraryProvider>().toggleTrackLike(track.id), icon: Icon(liked ? Icons.favorite_rounded : Icons.favorite_border_rounded, color: liked ? AppColors.accent : AppColors.muted, size: 19)),
        SizedBox(width: 42, child: Text(track.durationLabel, textAlign: TextAlign.end, style: const TextStyle(color: AppColors.muted, fontSize: 11))),
        PopupMenuButton<String>(
          tooltip: 'Track options',
          onSelected: (v) => _handleTrackAction(context, v, track),
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'next', child: Text('Play next')),
            PopupMenuItem(value: 'queue', child: Text('Add to queue')),
            PopupMenuItem(value: 'playlist', child: Text('Add to playlist')),
          ],
        ),
      ]),
    );
  }

  void _handleTrackAction(BuildContext context, String action, Track track) {
    final player = context.read<PlayerProvider>();
    switch (action) {
      case 'next':
        player.playNext(track);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${track.title} will play next')));
        break;
      case 'queue':
        player.addToQueue(track);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Added ${track.title} to queue')));
        break;
      case 'playlist':
        _showAddToPlaylistSheet(context, track);
        break;
    }
  }
}

void _showAddToPlaylistSheet(BuildContext context, Track track) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    showDragHandle: true,
    builder: (sheetContext) => Consumer<LibraryProvider>(builder: (context, library, _) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Add to playlist', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 14),
          if (library.playlists.isEmpty) const Padding(padding: EdgeInsets.symmetric(vertical: 18), child: Text('Create a playlist in Your Library first.', style: TextStyle(color: AppColors.muted))),
          ...library.playlists.map((playlist) => ListTile(
            leading: Artwork(path: playlist.coverArt, size: 42, radius: 9),
            title: Text(playlist.name),
            trailing: Icon(playlist.trackIds.contains(track.id) ? Icons.check_circle : Icons.add_circle_outline, color: AppColors.accent),
            onTap: () {
              library.addTrackToPlaylist(playlist.id, track.id);
              Navigator.pop(sheetContext);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Added to ${playlist.name}')));
            },
          )),
        ]),
      ),
    )),
  );
}

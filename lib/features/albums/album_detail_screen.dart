import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/widgets/artwork.dart';
import '../../core/widgets/music_cards.dart';
import '../../core/widgets/section_header.dart';
import '../../core/utils/formatters.dart';
import '../../providers/library_provider.dart';
import '../../providers/player_provider.dart';
import '../../services/catalog_service.dart';
import '../artists/artist_detail_screen.dart';

class AlbumDetailScreen extends StatelessWidget {
  const AlbumDetailScreen({super.key, required this.albumId});
  final String albumId;

  @override
  Widget build(BuildContext context) {
    final album = CatalogService.albumById(albumId);
    if (album == null) return const Scaffold(body: Center(child: Text('Album not found')));
    final tracks = CatalogService.tracksForAlbum(albumId);
    final duration = tracks.fold<Duration>(Duration.zero, (sum, track) => sum + track.duration);
    final saved = context.watch<LibraryProvider>().isAlbumSaved(albumId);
    return Scaffold(
      appBar: AppBar(title: const Text('Album'), backgroundColor: Colors.transparent),
      body: CustomScrollView(slivers: [
        SliverPadding(padding: const EdgeInsets.fromLTRB(24, 12, 24, 0), sliver: SliverToBoxAdapter(child: LayoutBuilder(builder: (context, constraints) {
          final wide = constraints.maxWidth > 640;
          return Flex(direction: wide ? Axis.horizontal : Axis.vertical, crossAxisAlignment: wide ? CrossAxisAlignment.end : CrossAxisAlignment.start, children: [
            Artwork(path: album.artwork, size: wide ? 250 : constraints.maxWidth * .72, radius: 20),
            SizedBox(width: wide ? 28 : 0, height: wide ? 0 : 22),
            ExpandedIfWide(wide: wide, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('ALBUM', style: TextStyle(color: AppColors.accent, fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              Text(album.title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -1)),
              const SizedBox(height: 8),
              InkWell(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ArtistDetailScreen(artistId: album.artistId))), child: Text(album.artist, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.text))),
              const SizedBox(height: 8),
              Text('${album.releaseYear}  •  ${tracks.length} tracks  •  ${formatDuration(duration)}', style: const TextStyle(color: AppColors.muted, fontSize: 11)),
              const SizedBox(height: 12),
              Text(album.description, style: const TextStyle(color: AppColors.muted, height: 1.5, fontSize: 12)),
              const SizedBox(height: 18),
              Wrap(spacing: 9, runSpacing: 9, children: [
                FilledButton.icon(onPressed: tracks.isEmpty ? null : () => context.read<PlayerProvider>().playTrack(tracks.first, collection: tracks), icon: const Icon(Icons.play_arrow_rounded), label: const Text('Play album')),
                OutlinedButton.icon(onPressed: () { final shuffled = List.of(tracks)..shuffle(); if (shuffled.isNotEmpty) context.read<PlayerProvider>().playTrack(shuffled.first, collection: shuffled); }, icon: const Icon(Icons.shuffle_rounded), label: const Text('Shuffle')),
                IconButton.filledTonal(tooltip: saved ? 'Remove from library' : 'Save album', onPressed: () => context.read<LibraryProvider>().toggleAlbumSaved(albumId), icon: Icon(saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded)),
                IconButton.filledTonal(tooltip: 'Copy album info', onPressed: () => _share(context, '${album.title} — ${album.artist} · DESVELO'), icon: const Icon(Icons.ios_share_rounded)),
              ]),
            ])),
          ]);
        }))),
        const SliverPadding(padding: EdgeInsets.fromLTRB(24, 30, 24, 10), sliver: SliverToBoxAdapter(child: SectionHeader(title: 'Track listing', subtitle: 'Original DESVELO instrumental demos'))),
        SliverPadding(padding: const EdgeInsets.symmetric(horizontal: 14), sliver: SliverList.builder(itemCount: tracks.length, itemBuilder: (context, index) => TrackTile(track: tracks[index], index: index, onTap: () => context.read<PlayerProvider>().playTrack(tracks[index], collection: tracks)))),
        const SliverToBoxAdapter(child: SizedBox(height: 35)),
      ]),
    );
  }

  Future<void> _share(BuildContext context, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Album details copied to clipboard.')));
  }
}

class ExpandedIfWide extends StatelessWidget {
  const ExpandedIfWide({super.key, required this.wide, required this.child});
  final bool wide;
  final Widget child;
  @override
  Widget build(BuildContext context) => wide ? Expanded(child: child) : child;
}


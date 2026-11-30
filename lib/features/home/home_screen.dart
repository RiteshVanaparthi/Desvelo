import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/widgets/artwork.dart';
import '../../core/widgets/music_cards.dart';
import '../../core/widgets/section_header.dart';
import '../../models/playlist.dart';
import '../../models/track.dart';
import '../../providers/auth_provider.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/library_provider.dart';
import '../../providers/player_provider.dart';
import '../../services/catalog_service.dart';
import '../albums/album_detail_screen.dart';
import '../artists/artist_detail_screen.dart';
import '../playlists/playlist_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onOpenSearch, required this.onOpenProfile});
  final VoidCallback onOpenSearch;
  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    final name = context.watch<AuthProvider>().displayName.split(' ').first;
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? 'Good morning' : hour < 17 ? 'Good afternoon' : 'Good evening';
    final library = context.watch<LibraryProvider>();
    final catalog = context.watch<CatalogProvider>();
    final recommendations = catalog.recommendations(library);
    final recent = library.recentTrackIds.map(CatalogService.trackById).whereType<Track>().toList();
    final recentToShow = recent.isEmpty ? CatalogService.tracks.take(4).toList() : recent.take(6).toList();
    final featured = [...CatalogService.featuredPlaylists, ...library.playlists].take(6).toList();

    return Scaffold(
      body: SafeArea(child: CustomScrollView(slivers: [
        SliverPadding(padding: const EdgeInsets.fromLTRB(24, 22, 24, 0), sliver: SliverToBoxAdapter(child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('$greeting, $name', style: const TextStyle(color: AppColors.muted, fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text('Find your frequency.', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -.8)),
          ])),
          IconButton.filledTonal(onPressed: onOpenSearch, tooltip: 'Search music', icon: const Icon(Icons.search_rounded)),
          const SizedBox(width: 8),
          GestureDetector(onTap: onOpenProfile, child: CircleAvatar(radius: 21, backgroundColor: AppColors.surfaceHigh, child: Text(name.isEmpty ? 'D' : name[0].toUpperCase(), style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w900)))),
        ]))),
        SliverPadding(padding: const EdgeInsets.fromLTRB(24, 22, 24, 0), sliver: SliverToBoxAdapter(child: _HeroBanner(onPlay: () => _play(context, CatalogService.tracks[0], CatalogService.tracks)))) ,
        SliverPadding(padding: const EdgeInsets.fromLTRB(24, 30, 24, 0), sliver: SliverToBoxAdapter(child: _QuickPicks(tracks: recentToShow.take(4).toList()))),
        if (recent.isNotEmpty)
          SliverPadding(padding: const EdgeInsets.fromLTRB(24, 30, 24, 0), sliver: SliverToBoxAdapter(child: _TrackSection(title: 'Recently played', subtitle: 'Pick up right where you left off', tracks: recentToShow))),
        SliverPadding(padding: const EdgeInsets.fromLTRB(24, 30, 24, 0), sliver: SliverToBoxAdapter(child: _MoodSection(onMood: (mood) {
          final matches = CatalogService.tracks.where((t) => t.mood.toLowerCase() == mood.toLowerCase()).toList();
          if (matches.isNotEmpty) _play(context, matches.first, matches);
        }))),
        SliverPadding(padding: const EdgeInsets.fromLTRB(24, 30, 24, 0), sliver: SliverToBoxAdapter(child: _TrackSection(title: 'Made for your orbit', subtitle: 'A mix shaped by your listening', tracks: recommendations.take(6).toList()))),
        SliverPadding(padding: const EdgeInsets.fromLTRB(24, 30, 24, 0), sliver: SliverToBoxAdapter(child: _PlaylistSection(playlists: featured))),
        SliverPadding(padding: const EdgeInsets.fromLTRB(24, 30, 24, 0), sliver: SliverToBoxAdapter(child: _AlbumSection())) ,
        SliverPadding(padding: const EdgeInsets.fromLTRB(24, 30, 24, 0), sliver: SliverToBoxAdapter(child: _ArtistSection())) ,
        const SliverToBoxAdapter(child: SizedBox(height: 38)),
      ])),
    );
  }

  static void _play(BuildContext context, Track track, List<Track> collection) {
    context.read<PlayerProvider>().playTrack(track, collection: collection);
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({required this.onPlay});
  final VoidCallback onPlay;
  @override
  Widget build(BuildContext context) => Container(
        height: 226,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF3B2B66), Color(0xFF1A1C36), Color(0xFF151521)]), border: Border.all(color: Colors.white.withValues(alpha: .08))),
        clipBehavior: Clip.antiAlias,
        child: Stack(children: [
          Positioned(right: -18, top: -38, child: Transform.rotate(angle: -.12, child: const Opacity(opacity: .82, child: Artwork(path: 'assets/artwork/weightless.jpg', size: 285, radius: 30)))),
          Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(colors: [const Color(0xFF171524).withValues(alpha: .15), const Color(0xFF171524).withValues(alpha: .92)], begin: Alignment.centerRight, end: Alignment.centerLeft)))),
          Positioned(left: 24, top: 24, right: 16, bottom: 24, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: AppColors.accent.withValues(alpha: .22), borderRadius: BorderRadius.circular(40)), child: const Text('DESVELO ORIGINALS  •  FEATURED', style: TextStyle(fontSize: 9, letterSpacing: 1.2, fontWeight: FontWeight.w900))),
            const Spacer(),
            Text('A little more\nnight in your day.', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900, height: 1.06, letterSpacing: -1.1)),
            const SizedBox(height: 8),
            const Text('A softer soundtrack for wherever you are.', style: TextStyle(color: Color(0xFFC4C0D5), fontSize: 11.5)),
            const SizedBox(height: 14),
            FilledButton.icon(onPressed: onPlay, icon: const Icon(Icons.play_arrow_rounded, size: 19), label: const Text('Play collection'), style: FilledButton.styleFrom(backgroundColor: AppColors.accent, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12))),
          ])),
        ]),
      );
}

class _QuickPicks extends StatelessWidget {
  const _QuickPicks({required this.tracks});
  final List<Track> tracks;
  @override
  Widget build(BuildContext context) {
    final values = tracks.isEmpty ? CatalogService.tracks.take(4).toList() : tracks;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SectionHeader(title: 'Your quick picks'),
      LayoutBuilder(builder: (context, constraints) {
        final columns = constraints.maxWidth > 820 ? 4 : 2;
        final width = (constraints.maxWidth - (columns - 1) * 10) / columns;
        return Wrap(spacing: 10, runSpacing: 10, children: values.take(columns * 2).map((track) => SizedBox(width: width, child: Material(color: AppColors.surface, borderRadius: BorderRadius.circular(12), clipBehavior: Clip.antiAlias, child: InkWell(onTap: () => context.read<PlayerProvider>().playTrack(track), child: Row(children: [Artwork(path: track.artwork, size: 54, radius: 0), const SizedBox(width: 11), Expanded(child: Text(track.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800))), const SizedBox(width: 7), const Icon(Icons.play_arrow_rounded, color: AppColors.accent, size: 22), const SizedBox(width: 9)]))))).toList());
      }),
    ]);
  }
}

class _TrackSection extends StatelessWidget {
  const _TrackSection({required this.title, required this.subtitle, required this.tracks});
  final String title;
  final String subtitle;
  final List<Track> tracks;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    SectionHeader(title: title, subtitle: subtitle, actionLabel: 'Play all', onAction: tracks.isEmpty ? null : () => context.read<PlayerProvider>().playTrack(tracks.first, collection: tracks)),
    ...tracks.take(5).map((track) => TrackTile(track: track, compact: true, onTap: () => context.read<PlayerProvider>().playTrack(track, collection: tracks))),
  ]);
}

class _MoodSection extends StatelessWidget {
  const _MoodSection({required this.onMood});
  final ValueChanged<String> onMood;
  static const moods = [
    ('Chill', Icons.spa_outlined, Color(0xFF236E78)), ('Focus', Icons.center_focus_strong, Color(0xFF434C8F)),
    ('Workout', Icons.bolt_rounded, Color(0xFF92503F)), ('Sleep', Icons.nightlight_outlined, Color(0xFF4D3C83)),
    ('Happy', Icons.wb_sunny_outlined, Color(0xFF8B6A36)), ('Romantic', Icons.favorite_border_rounded, Color(0xFF854E71)), ('Party', Icons.celebration_outlined, Color(0xFF76509B)), ('Sad', Icons.cloud_outlined, Color(0xFF465477)),
  ];
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const SectionHeader(title: 'Find your mood', subtitle: 'A sound for every version of you'),
    Wrap(spacing: 9, runSpacing: 9, children: moods.map((m) => InkWell(onTap: () => onMood(m.$1), borderRadius: BorderRadius.circular(12), child: Container(width: 132, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14), decoration: BoxDecoration(color: m.$3.withValues(alpha: .24), borderRadius: BorderRadius.circular(12), border: Border.all(color: m.$3.withValues(alpha: .35))), child: Row(children: [Icon(m.$2, color: Colors.white, size: 17), const SizedBox(width: 8), Text(m.$1, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800))])))).toList()),
  ]);
}

class _PlaylistSection extends StatelessWidget {
  const _PlaylistSection({required this.playlists});
  final List<Playlist> playlists;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const SectionHeader(title: 'Playlists for the moment', subtitle: 'Curated for your next chapter'),
    SizedBox(height: 270, child: ListView.separated(scrollDirection: Axis.horizontal, itemCount: playlists.length, separatorBuilder: (_, _) => const SizedBox(width: 15), itemBuilder: (context, index) {
      final playlist = playlists[index];
      final tracks = playlist.trackIds.map(CatalogService.trackById).whereType<Track>().toList();
      return PlaylistCard(playlist: playlist, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PlaylistDetailScreen(playlistId: playlist.id, initialPlaylist: playlist))), onPlay: tracks.isEmpty ? null : () => context.read<PlayerProvider>().playTrack(tracks.first, collection: tracks));
    })),
  ]);
}

class _AlbumSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const SectionHeader(title: 'Albums worth the replay', subtitle: 'Full worlds, one cover at a time'),
    SizedBox(height: 280, child: ListView.separated(scrollDirection: Axis.horizontal, itemCount: CatalogService.albums.length, separatorBuilder: (_, _) => const SizedBox(width: 15), itemBuilder: (context, index) {
      final album = CatalogService.albums[index]; final tracks = CatalogService.tracksForAlbum(album.id);
      return AlbumCard(album: album, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AlbumDetailScreen(albumId: album.id))), onPlay: tracks.isEmpty ? null : () => context.read<PlayerProvider>().playTrack(tracks.first, collection: tracks));
    })),
  ]);
}

class _ArtistSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const SectionHeader(title: 'Artists in your orbit', subtitle: 'Meet the voices behind the atmosphere'),
    SizedBox(height: 166, child: ListView.separated(scrollDirection: Axis.horizontal, itemCount: CatalogService.artists.length, separatorBuilder: (_, _) => const SizedBox(width: 14), itemBuilder: (context, index) {
      final artist = CatalogService.artists[index];
      return ArtistCard(artist: artist, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ArtistDetailScreen(artistId: artist.id))));
    })),
  ]);
}

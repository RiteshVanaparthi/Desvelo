import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/widgets/artwork.dart';
import '../../core/widgets/music_cards.dart';
import '../../core/widgets/section_header.dart';
import '../../models/track.dart';
import '../../providers/player_provider.dart';
import '../../services/catalog_service.dart';
import '../albums/album_detail_screen.dart';
import '../artists/artist_detail_screen.dart';
import '../playlists/playlist_detail_screen.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});
  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  String _genre = 'All';
  static const _genres = [
    'All',
    'Electronic',
    'Indie',
    'Ambient',
    'Dream pop',
    'R&B',
    'Synthwave',
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = _genre == 'All'
        ? CatalogService.tracks
        : CatalogService.tracks
              .where((t) => t.genre.toLowerCase() == _genre.toLowerCase())
              .toList();
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'DISCOVER',
                      style: TextStyle(
                        color: AppColors.accent,
                        letterSpacing: 2.4,
                        fontWeight: FontWeight.w900,
                        fontSize: 10,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      'Something new\nis out there.',
                      style: Theme.of(context).textTheme.headlineLarge
                          ?.copyWith(
                            fontWeight: FontWeight.w900,
                            letterSpacing: -1.3,
                            height: 1.04,
                          ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Explore sounds, scenes and stories beyond your usual rotation.',
                      style: TextStyle(
                        color: AppColors.muted,
                        fontSize: 12.5,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 23, 24, 0),
              sliver: SliverToBoxAdapter(
                child: _DiscoverHero(
                  onPlay: () {
                    final tracks = CatalogService.tracks
                        .where((t) => t.mood == 'Drive')
                        .toList();
                    if (tracks.isNotEmpty) {
                      context.read<PlayerProvider>().playTrack(
                        tracks.first,
                        collection: tracks,
                      );
                    }
                  },
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 30, 24, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionHeader(
                      title: 'Browse by sound',
                      subtitle: 'Find your favourite corner of the universe',
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _genres
                          .map(
                            (genre) => ChoiceChip(
                              label: Text(genre),
                              selected: _genre == genre,
                              onSelected: (_) => setState(() => _genre = genre),
                              selectedColor: AppColors.accent.withValues(
                                alpha: .25,
                              ),
                              side: BorderSide(
                                color: _genre == genre
                                    ? AppColors.accent
                                    : AppColors.border,
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 26, 24, 0),
              sliver: SliverToBoxAdapter(child: _GenreGrid()),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 30, 24, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(
                      title: _genre == 'All'
                          ? 'Trending right now'
                          : 'The $_genre edit',
                      subtitle: 'Original DESVELO demo sessions',
                      actionLabel: filtered.isNotEmpty ? 'Play all' : null,
                      onAction: filtered.isEmpty
                          ? null
                          : () => context.read<PlayerProvider>().playTrack(
                              filtered.first,
                              collection: filtered,
                            ),
                    ),
                    ...filtered.map(
                      (track) => TrackTile(
                        track: track,
                        onTap: () => context.read<PlayerProvider>().playTrack(
                          track,
                          collection: filtered,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 30, 24, 0),
              sliver: SliverToBoxAdapter(child: _CollectionsSection()),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 30, 24, 0),
              sliver: SliverToBoxAdapter(child: _AlbumDiscoverSection()),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 36 + MediaQuery.paddingOf(context).bottom,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DiscoverHero extends StatelessWidget {
  const _DiscoverHero({required this.onPlay});
  final VoidCallback onPlay;
  @override
  Widget build(BuildContext context) => Container(
    height: 184,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(22),
      gradient: const LinearGradient(
        colors: [Color(0xFF345E69), Color(0xFF292046), Color(0xFF171723)],
      ),
    ),
    child: Stack(
      children: [
        Positioned(
          right: -14,
          top: -24,
          child: Transform.rotate(
            angle: .12,
            child: const Artwork(
              path: 'assets/artwork/neon_coast.jpg',
              size: 220,
              radius: 28,
            ),
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerRight,
                end: Alignment.centerLeft,
                colors: [
                  Colors.transparent,
                  const Color(0xFF141622).withValues(alpha: .93),
                ],
                stops: const [0, .72],
              ),
            ),
          ),
        ),
        Positioned(
          left: 22,
          top: 20,
          bottom: 18,
          width: 250,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'THE NIGHT SHIFT',
                style: TextStyle(
                  color: AppColors.mint,
                  fontSize: 9,
                  letterSpacing: 1.8,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Spacer(),
              Text(
                'Turn the world\ndown a little.',
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w900, height: 1.1),
              ),
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                onPressed: onPlay,
                icon: const Icon(Icons.play_arrow_rounded, size: 18),
                label: const Text('Explore the mix'),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: .13),
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _GenreGrid extends StatelessWidget {
  final items = const [
    (
      'Electronic',
      Icons.bolt_rounded,
      Color(0xFF45336D),
      'assets/artwork/neon_coast.jpg',
    ),
    (
      'Indie',
      Icons.waves_rounded,
      Color(0xFF3F5D62),
      'assets/artwork/paper_moons.jpg',
    ),
    (
      'Ambient',
      Icons.cloud_outlined,
      Color(0xFF33466F),
      'assets/artwork/blue_hour.jpg',
    ),
    (
      'R&B',
      Icons.favorite_border_rounded,
      Color(0xFF70435F),
      'assets/artwork/night_bloom.jpg',
    ),
  ];
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SectionHeader(
        title: 'Explore a genre',
        subtitle: 'A few worlds to step into',
      ),
      LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth > 760 ? 4 : 2;
          final width = (constraints.maxWidth - (columns - 1) * 10) / columns;
          return Wrap(
            spacing: 10,
            runSpacing: 10,
            children: items
                .map(
                  (item) => SizedBox(
                    width: width,
                    height: 120,
                    child: Material(
                      color: item.$3,
                      borderRadius: BorderRadius.circular(16),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () {
                          final tracks = CatalogService.tracks
                              .where((t) => t.genre == item.$1)
                              .toList();
                          if (tracks.isNotEmpty) {
                            context.read<PlayerProvider>().playTrack(
                              tracks.first,
                              collection: tracks,
                            );
                          }
                        },
                        child: Stack(
                          children: [
                            Positioned(
                              right: -9,
                              bottom: -10,
                              child: Transform.rotate(
                                angle: -.15,
                                child: Opacity(
                                  opacity: .52,
                                  child: Artwork(
                                    path: item.$4,
                                    size: 100,
                                    radius: 16,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              left: 14,
                              top: 14,
                              child: Icon(item.$2, size: 22),
                            ),
                            Positioned(
                              left: 14,
                              bottom: 14,
                              child: Text(
                                item.$1,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          );
        },
      ),
    ],
  );
}

class _CollectionsSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SectionHeader(
        title: 'Featured collections',
        subtitle: 'Hand-picked routes through the catalogue',
      ),
      SizedBox(
        height: 270,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: CatalogService.featuredPlaylists.length,
          separatorBuilder: (_, _) => const SizedBox(width: 14),
          itemBuilder: (context, index) {
            final playlist = CatalogService.featuredPlaylists[index];
            final tracks = playlist.trackIds
                .map(CatalogService.trackById)
                .whereType<Track>()
                .toList();
            return PlaylistCard(
              playlist: playlist,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PlaylistDetailScreen(
                    playlistId: playlist.id,
                    initialPlaylist: playlist,
                  ),
                ),
              ),
              onPlay: () => context.read<PlayerProvider>().playTrack(
                tracks.first,
                collection: tracks,
              ),
            );
          },
        ),
      ),
    ],
  );
}

class _AlbumDiscoverSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SectionHeader(title: 'Fresh album worlds'),
      SizedBox(
        height: 280,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: CatalogService.albums.length,
          separatorBuilder: (_, _) => const SizedBox(width: 14),
          itemBuilder: (context, index) {
            final album = CatalogService.albums[index];
            final tracks = CatalogService.tracksForAlbum(album.id);
            return AlbumCard(
              album: album,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AlbumDetailScreen(albumId: album.id),
                ),
              ),
              onPlay: () => context.read<PlayerProvider>().playTrack(
                tracks.first,
                collection: tracks,
              ),
            );
          },
        ),
      ),
      const SizedBox(height: 26),
      const SectionHeader(title: 'Artists to know'),
      SizedBox(
        height: 160,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: CatalogService.artists.length,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (context, index) {
            final artist = CatalogService.artists[index];
            return ArtistCard(
              artist: artist,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ArtistDetailScreen(artistId: artist.id),
                ),
              ),
            );
          },
        ),
      ),
    ],
  );
}

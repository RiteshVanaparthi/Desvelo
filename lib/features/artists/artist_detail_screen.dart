import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/widgets/music_cards.dart';
import '../../core/widgets/section_header.dart';
import '../../providers/library_provider.dart';
import '../../providers/player_provider.dart';
import '../../services/catalog_service.dart';
import '../albums/album_detail_screen.dart';

class ArtistDetailScreen extends StatelessWidget {
  const ArtistDetailScreen({super.key, required this.artistId});
  final String artistId;

  @override
  Widget build(BuildContext context) {
    final artist = CatalogService.artistById(artistId);
    if (artist == null) {
      return const Scaffold(body: Center(child: Text('Artist not found')));
    }
    final tracks = CatalogService.tracksForArtist(artistId);
    final albums = CatalogService.albums
        .where((a) => a.artistId == artistId)
        .toList();
    final related = CatalogService.artists
        .where((a) => a.id != artistId)
        .take(4)
        .toList();
    final followed = context.watch<LibraryProvider>().isArtistFollowed(
      artistId,
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Artist'),
        backgroundColor: Colors.transparent,
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: SizedBox(
              height: 280,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    artist.artwork,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        Container(color: AppColors.surfaceHigh),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: .12),
                          AppColors.background.withValues(alpha: .98),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 24,
                    right: 24,
                    bottom: 22,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'ARTIST',
                          style: TextStyle(
                            color: AppColors.mint,
                            fontSize: 10,
                            letterSpacing: 2.2,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          artist.name,
                          style: Theme.of(context).textTheme.headlineLarge
                              ?.copyWith(
                                fontWeight: FontWeight.w900,
                                letterSpacing: -1.4,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${artist.monthlyListeners} monthly listeners  •  ${artist.genre}',
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 9,
                          children: [
                            FilledButton.icon(
                              onPressed: tracks.isEmpty
                                  ? null
                                  : () => context
                                        .read<PlayerProvider>()
                                        .playTrack(
                                          tracks.first,
                                          collection: tracks,
                                        ),
                              icon: const Icon(Icons.play_arrow_rounded),
                              label: const Text('Play artist'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => context
                                  .read<LibraryProvider>()
                                  .toggleArtistFollow(artistId),
                              icon: Icon(
                                followed
                                    ? Icons.check_rounded
                                    : Icons.add_rounded,
                              ),
                              label: Text(followed ? 'Following' : 'Follow'),
                            ),
                            IconButton.filledTonal(
                              tooltip: 'Start artist radio',
                              onPressed: () {
                                final genre = tracks.isNotEmpty
                                    ? tracks.first.genre
                                    : artist.genre;
                                final radio = [
                                  ...tracks,
                                  ...CatalogService.tracks.where(
                                    (t) =>
                                        t.artistId != artistId &&
                                        t.genre == genre,
                                  ),
                                ];
                                if (radio.isNotEmpty) {
                                  context.read<PlayerProvider>().playTrack(
                                    radio.first,
                                    collection: radio,
                                  );
                                }
                              },
                              icon: const Icon(Icons.radio_rounded),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 26, 24, 8),
            sliver: SliverToBoxAdapter(
              child: Text(
                artist.bio,
                style: const TextStyle(
                  color: AppColors.muted,
                  height: 1.55,
                  fontSize: 12.5,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 8),
            sliver: SliverToBoxAdapter(
              child: SectionHeader(
                title: 'Popular tracks',
                actionLabel: tracks.isNotEmpty ? 'Play all' : null,
                onAction: tracks.isEmpty
                    ? null
                    : () => context.read<PlayerProvider>().playTrack(
                        tracks.first,
                        collection: tracks,
                      ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            sliver: SliverList.builder(
              itemCount: tracks.length,
              itemBuilder: (context, index) => TrackTile(
                track: tracks[index],
                index: index,
                onTap: () => context.read<PlayerProvider>().playTrack(
                  tracks[index],
                  collection: tracks,
                ),
              ),
            ),
          ),
          if (albums.isNotEmpty)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 26, 24, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionHeader(title: 'Albums & releases'),
                    SizedBox(
                      height: 280,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: albums.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 14),
                        itemBuilder: (context, index) => AlbumCard(
                          album: albums[index],
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  AlbumDetailScreen(albumId: albums[index].id),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 26, 24, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(title: 'You might also like'),
                  SizedBox(
                    height: 160,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: related.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (context, index) => ArtistCard(
                        artist: related[index],
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ArtistDetailScreen(artistId: related[index].id),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }
}

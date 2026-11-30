import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/music_cards.dart';
import '../../providers/library_provider.dart';
import '../../providers/player_provider.dart';
import '../../providers/search_provider.dart';
import '../../services/catalog_service.dart';
import '../albums/album_detail_screen.dart';
import '../artists/artist_detail_screen.dart';
import '../playlists/playlist_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  static const categories = ['All', 'Songs', 'Artists', 'Albums', 'Playlists'];
  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final search = context.watch<SearchProvider>();
    final library = context.watch<LibraryProvider>();
    final allPlaylists = [...CatalogService.featuredPlaylists, ...library.playlists];
    final tracks = search.searchTracks(CatalogService.tracks);
    final artists = search.searchArtists(CatalogService.artists);
    final albums = search.searchAlbums(CatalogService.albums);
    final playlists = search.searchPlaylists(allPlaylists);
    final hasQuery = search.query.trim().isNotEmpty;
    final count = switch (search.category) {
      'Songs' => tracks.length,
      'Artists' => artists.length,
      'Albums' => albums.length,
      'Playlists' => playlists.length,
      _ => tracks.length + artists.length + albums.length + playlists.length,
    };

    return Scaffold(
      body: SafeArea(child: CustomScrollView(slivers: [
        SliverPadding(padding: const EdgeInsets.fromLTRB(24, 26, 24, 0), sliver: SliverToBoxAdapter(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('SEARCH', style: TextStyle(color: AppColors.accent, fontSize: 10, letterSpacing: 2.4, fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          Text('What sounds\nlike you?', style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -1.2, height: 1.02)),
          const SizedBox(height: 22),
          TextField(controller: _controller, onChanged: search.setQuery, onSubmitted: (value) => context.read<LibraryProvider>().recordSearch(value), textInputAction: TextInputAction.search, decoration: InputDecoration(hintText: 'Songs, artists, albums, playlists…', prefixIcon: const Icon(Icons.search_rounded), suffixIcon: _controller.text.isEmpty ? null : IconButton(onPressed: () { _controller.clear(); search.clear(); setState(() {}); }, icon: const Icon(Icons.close_rounded)), filled: true, fillColor: AppColors.surface, border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none))),
          const SizedBox(height: 15),
          SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: categories.map((category) => Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(category), selected: search.category == category, onSelected: (_) => search.setCategory(category), selectedColor: AppColors.accent.withValues(alpha: .24), side: BorderSide(color: search.category == category ? AppColors.accent : AppColors.border)))).toList())),
        ]))),
        if (!hasQuery) ...[
          SliverPadding(padding: const EdgeInsets.fromLTRB(24, 30, 24, 0), sliver: SliverToBoxAdapter(child: _RecentSearches(history: library.searchHistory, onSelect: (q) { _controller.text = q; search.setQuery(q); }, onClear: library.clearSearchHistory, onRemove: library.removeSearch))),
          SliverPadding(padding: const EdgeInsets.fromLTRB(24, 30, 24, 0), sliver: SliverToBoxAdapter(child: _TrendingSearches(onSelect: (q) { _controller.text = q; search.setQuery(q); }))),
          SliverPadding(padding: const EdgeInsets.fromLTRB(24, 30, 24, 0), sliver: SliverToBoxAdapter(child: _TopSearchTracks())),
        ] else if (count == 0) ...[
          const SliverFillRemaining(hasScrollBody: false, child: Center(child: Padding(padding: EdgeInsets.all(32), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.search_off_rounded, size: 52, color: AppColors.muted), SizedBox(height: 16), Text('No matching sounds yet', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17)), SizedBox(height: 7), Text('Try another title, artist or album name.', style: TextStyle(color: AppColors.muted), textAlign: TextAlign.center)]))))
        ] else ...[
          SliverPadding(padding: const EdgeInsets.fromLTRB(24, 24, 24, 0), sliver: SliverToBoxAdapter(child: Text('$count results for “${search.query}”', style: const TextStyle(color: AppColors.muted, fontSize: 12)))),
          if (search.category == 'All' || search.category == 'Songs')
            SliverPadding(padding: const EdgeInsets.fromLTRB(24, 16, 24, 0), sliver: SliverToBoxAdapter(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [SectionHeader(title: 'Songs', actionLabel: tracks.isNotEmpty ? 'Play all' : null, onAction: tracks.isEmpty ? null : () => context.read<PlayerProvider>().playTrack(tracks.first, collection: tracks)), ...tracks.map((track) => TrackTile(track: track, onTap: () => context.read<PlayerProvider>().playTrack(track, collection: tracks)))]))),
          if (search.category == 'All' || search.category == 'Artists')
            SliverPadding(padding: const EdgeInsets.fromLTRB(24, 24, 24, 0), sliver: SliverToBoxAdapter(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const SectionHeader(title: 'Artists'), Wrap(spacing: 14, runSpacing: 14, children: artists.map((artist) => ArtistCard(artist: artist, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ArtistDetailScreen(artistId: artist.id))))).toList())]))),
          if (search.category == 'All' || search.category == 'Albums')
            SliverPadding(padding: const EdgeInsets.fromLTRB(24, 24, 24, 0), sliver: SliverToBoxAdapter(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const SectionHeader(title: 'Albums'), Wrap(spacing: 14, runSpacing: 18, children: albums.map((album) => SizedBox(width: 148, child: AlbumCard(album: album, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AlbumDetailScreen(albumId: album.id)))))).toList())]))),
          if (search.category == 'All' || search.category == 'Playlists')
            SliverPadding(padding: const EdgeInsets.fromLTRB(24, 24, 24, 0), sliver: SliverToBoxAdapter(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const SectionHeader(title: 'Playlists'), Wrap(spacing: 14, runSpacing: 18, children: playlists.map((playlist) => SizedBox(width: 148, child: PlaylistCard(playlist: playlist, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PlaylistDetailScreen(playlistId: playlist.id, initialPlaylist: playlist)))))).toList())]))),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: 40)),
      ])),
    );
  }
}

class _RecentSearches extends StatelessWidget {
  const _RecentSearches({required this.history, required this.onSelect, required this.onClear, required this.onRemove});
  final List<String> history;
  final ValueChanged<String> onSelect;
  final VoidCallback onClear;
  final ValueChanged<String> onRemove;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    SectionHeader(title: 'Recent searches', actionLabel: history.isNotEmpty ? 'Clear all' : null, onAction: onClear),
    if (history.isEmpty) const Text('Your recent searches will appear here.', style: TextStyle(color: AppColors.muted, fontSize: 12))
    else ...history.map((q) => ListTile(dense: true, contentPadding: EdgeInsets.zero, leading: const Icon(Icons.history_rounded, color: AppColors.muted), title: Text(q, style: const TextStyle(fontSize: 13)), trailing: IconButton(icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.muted), onPressed: () => onRemove(q)), onTap: () => onSelect(q))),
  ]);
}

class _TrendingSearches extends StatelessWidget {
  const _TrendingSearches({required this.onSelect});
  final ValueChanged<String> onSelect;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const SectionHeader(title: 'Try searching for', subtitle: 'A few starting points from the catalogue'),
    Wrap(spacing: 8, runSpacing: 8, children: ['Luma Vale', 'Night Bloom', 'Electronic', 'Blue Hour', 'Kairo', 'Ambient'].map((q) => ActionChip(avatar: const Icon(Icons.trending_up_rounded, size: 15), label: Text(q), onPressed: () => onSelect(q), side: const BorderSide(color: AppColors.border))).toList()),
  ]);
}

class _TopSearchTracks extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const SectionHeader(title: 'A good place to start'),
    ...CatalogService.tracks.take(5).map((track) => TrackTile(track: track, onTap: () => context.read<PlayerProvider>().playTrack(track, collection: CatalogService.tracks))),
  ]);
}

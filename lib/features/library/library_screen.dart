import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/widgets/artwork.dart';
import '../../core/widgets/music_cards.dart';
import '../../core/widgets/primary_button.dart';
import '../../models/album.dart';
import '../../models/artist.dart';
import '../../models/playlist.dart';
import '../../models/track.dart';
import '../../providers/library_provider.dart';
import '../../providers/player_provider.dart';
import '../../services/catalog_service.dart';
import '../albums/album_detail_screen.dart';
import '../artists/artist_detail_screen.dart';
import '../playlists/playlist_detail_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});
  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  bool _grid = true;
  String _sort = 'Recently added';
  @override
  void initState() { super.initState(); _tabs = TabController(length: 6, vsync: this); }
  @override
  void dispose() { _tabs.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryProvider>();
    final liked = library.likedTrackIds.map(CatalogService.trackById).whereType<Track>().toList();
    final albums = library.savedAlbumIds.map(CatalogService.albumById).whereType<Album>().toList();
    final artists = library.followedArtistIds.map(CatalogService.artistById).whereType<Artist>().toList();
    final recent = library.recentTrackIds.map(CatalogService.trackById).whereType<Track>().toList();
    final playlists = _sortedPlaylists(library.playlists);

    return Scaffold(
      body: SafeArea(child: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(24, 22, 24, 15), child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('YOUR LIBRARY', style: TextStyle(color: AppColors.accent, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 2.2)), const SizedBox(height: 5), Text('Your sound, saved.', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -.8))])),
          IconButton(tooltip: _grid ? 'Switch to list view' : 'Switch to grid view', onPressed: () => setState(() => _grid = !_grid), icon: Icon(_grid ? Icons.view_list_rounded : Icons.grid_view_rounded)),
          PopupMenuButton<String>(tooltip: 'Sort library', initialValue: _sort, onSelected: (v) => setState(() => _sort = v), itemBuilder: (_) => const [PopupMenuItem(value: 'Recently added', child: Text('Recently added')), PopupMenuItem(value: 'Name A–Z', child: Text('Name A–Z')), PopupMenuItem(value: 'Most tracks', child: Text('Most tracks'))], icon: const Icon(Icons.sort_rounded)),
        ])),
        TabBar(controller: _tabs, isScrollable: true, tabAlignment: TabAlignment.start, dividerColor: Colors.transparent, labelColor: AppColors.text, unselectedLabelColor: AppColors.muted, indicatorColor: AppColors.accent, indicatorSize: TabBarIndicatorSize.label, tabs: const [Tab(text: 'Liked songs'), Tab(text: 'Playlists'), Tab(text: 'Albums'), Tab(text: 'Artists'), Tab(text: 'Recently played'), Tab(text: 'Offline')]),
        const SizedBox(height: 8),
        Expanded(child: TabBarView(controller: _tabs, children: [
          _TrackList(tracks: liked, emptyTitle: 'Nothing liked yet', emptyText: 'Tap the heart on a track to keep it close.'),
          _PlaylistLibrary(playlists: playlists, grid: _grid, onCreate: _createPlaylist),
          _AlbumLibrary(albums: albums, grid: _grid),
          _ArtistLibrary(artists: artists),
          _TrackList(tracks: recent, emptyTitle: 'Your listening story starts here', emptyText: 'Play a track and it will show up in your history.'),
          const _TrackList(tracks: CatalogService.tracks, emptyTitle: 'No offline tracks', emptyText: 'DESVELO demo samples are bundled with the app and available offline.'),
        ])),
      ])),
    );
  }

  List<Playlist> _sortedPlaylists(List<Playlist> values) {
    final list = List<Playlist>.of(values);
    switch (_sort) {
      case 'Name A–Z':
        list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        break;
      case 'Most tracks':
        list.sort((a, b) => b.trackIds.length.compareTo(a.trackIds.length));
        break;
      default:
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
    }
    return list;
  }

  Future<void> _createPlaylist() async {
    final result = await showDialog<_PlaylistDraft>(context: context, builder: (_) => const _CreatePlaylistDialog());
    if (result == null || !mounted) return;
    final playlist = context.read<LibraryProvider>().createPlaylist(result.name, description: result.description, coverArt: result.coverArt);
    if (!mounted) return;
    Navigator.push(context, MaterialPageRoute(builder: (_) => PlaylistDetailScreen(playlistId: playlist.id)));
  }
}

class _TrackList extends StatelessWidget {
  const _TrackList({required this.tracks, required this.emptyTitle, required this.emptyText});
  final List<Track> tracks;
  final String emptyTitle;
  final String emptyText;
  @override
  Widget build(BuildContext context) => tracks.isEmpty
      ? _EmptyLibrary(title: emptyTitle, text: emptyText, icon: Icons.music_note_rounded)
      : ListView.builder(padding: const EdgeInsets.fromLTRB(16, 8, 16, 30), itemCount: tracks.length, itemBuilder: (context, index) => TrackTile(track: tracks[index], index: index, onTap: () => context.read<PlayerProvider>().playTrack(tracks[index], collection: tracks)));
}

class _PlaylistLibrary extends StatelessWidget {
  const _PlaylistLibrary({required this.playlists, required this.grid, required this.onCreate});
  final List<Playlist> playlists;
  final bool grid;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    if (playlists.isEmpty) {
      return _EmptyLibrary(
        title: 'Make it yours',
        text: 'Create a playlist for every mood, moment or memory.',
        icon: Icons.library_add_rounded,
        action: 'Create playlist',
        onAction: onCreate,
      );
    }

    if (grid) {
      return GridView.builder(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 195,
          mainAxisExtent: 235,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: playlists.length + 1,
        itemBuilder: (context, index) {
          if (index == playlists.length) return _CreatePlaylistCard(onTap: onCreate);
          final playlist = playlists[index];
          final tracks = playlist.trackIds.map(CatalogService.trackById).whereType<Track>().toList();
          return PlaylistCard(
            playlist: playlist,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PlaylistDetailScreen(playlistId: playlist.id))),
            onPlay: tracks.isEmpty ? null : () => context.read<PlayerProvider>().playTrack(tracks.first, collection: tracks),
          );
        },
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Align(alignment: Alignment.centerLeft, child: OutlinedButton.icon(onPressed: onCreate, icon: const Icon(Icons.add_rounded), label: const Text('Create playlist'))),
        const SizedBox(height: 12),
        ...playlists.map((playlist) => ListTile(
              leading: Artwork(path: playlist.coverArt, size: 48, radius: 10),
              title: Text(playlist.name, style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text('${playlist.trackIds.length} tracks', style: const TextStyle(color: AppColors.muted)),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PlaylistDetailScreen(playlistId: playlist.id))),
            )),
      ],
    );
  }
}

class _CreatePlaylistCard extends StatelessWidget {
  const _CreatePlaylistCard({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(onTap: onTap, borderRadius: BorderRadius.circular(18), child: Container(decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.border)), child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.add_circle_outline_rounded, size: 38, color: AppColors.accent), SizedBox(height: 12), Text('Create playlist', style: TextStyle(fontWeight: FontWeight.w800))])));
}

class _AlbumLibrary extends StatelessWidget {
  const _AlbumLibrary({required this.albums, required this.grid});
  final List<Album> albums;
  final bool grid;

  @override
  Widget build(BuildContext context) {
    if (albums.isEmpty) {
      return const _EmptyLibrary(title: 'Save an album', text: 'Open an album and tap the library button to keep it here.', icon: Icons.album_outlined);
    }
    if (grid) {
      return GridView.builder(
        padding: const EdgeInsets.all(18),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 190,
          mainAxisExtent: 250,
          crossAxisSpacing: 16,
          mainAxisSpacing: 18,
        ),
        itemCount: albums.length,
        itemBuilder: (context, index) => AlbumCard(
          album: albums[index],
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AlbumDetailScreen(albumId: albums[index].id))),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: albums.map((album) => ListTile(
        leading: Artwork(path: album.artwork, size: 46),
        title: Text(album.title),
        subtitle: Text(album.artist),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AlbumDetailScreen(albumId: album.id))),
      )).toList(),
    );
  }
}

class _ArtistLibrary extends StatelessWidget {
  const _ArtistLibrary({required this.artists});
  final List<Artist> artists;

  @override
  Widget build(BuildContext context) {
    if (artists.isEmpty) {
      return const _EmptyLibrary(title: 'Follow an artist', text: 'Your favourite artists will be gathered here.', icon: Icons.person_add_alt_1_rounded);
    }
    return GridView.builder(
      padding: const EdgeInsets.all(20),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 175,
        mainAxisExtent: 160,
        crossAxisSpacing: 15,
        mainAxisSpacing: 16,
      ),
      itemCount: artists.length,
      itemBuilder: (context, index) => ArtistCard(
        artist: artists[index],
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ArtistDetailScreen(artistId: artists[index].id))),
      ),
    );
  }
}

class _EmptyLibrary extends StatelessWidget {
  const _EmptyLibrary({required this.title, required this.text, required this.icon, this.action, this.onAction});
  final String title;
  final String text;
  final IconData icon;
  final String? action;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(32), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Container(width: 72, height: 72, decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(22)), child: Icon(icon, size: 32, color: AppColors.accent)), const SizedBox(height: 18), Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)), const SizedBox(height: 8), Text(text, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted, fontSize: 12, height: 1.5)), if (action != null) ...[const SizedBox(height: 18), SizedBox(width: 180, child: PrimaryButton(label: action!, onPressed: onAction))]])));
}

class _PlaylistDraft {
  const _PlaylistDraft(this.name, this.description, this.coverArt);
  final String name;
  final String description;
  final String coverArt;
}

class _CreatePlaylistDialog extends StatefulWidget {
  const _CreatePlaylistDialog();
  @override
  State<_CreatePlaylistDialog> createState() => _CreatePlaylistDialogState();
}

class _CreatePlaylistDialogState extends State<_CreatePlaylistDialog> {
  final _key = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _description = TextEditingController();
  String _coverArt = 'assets/artwork/weightless.jpg';
  static const _coverOptions = [
    'assets/artwork/weightless.jpg',
    'assets/artwork/neon_coast.jpg',
    'assets/artwork/after_the_rain.jpg',
    'assets/artwork/slow_motion.jpg',
    'assets/artwork/blue_hour.jpg',
    'assets/artwork/paper_moons.jpg',
    'assets/artwork/orbiting.jpg',
    'assets/artwork/soft_focus.jpg',
    'assets/artwork/velvet_static.jpg',
    'assets/artwork/golden.jpg',
    'assets/artwork/night_bloom.jpg',
    'assets/artwork/open_skies.jpg',
  ];

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        scrollable: true,
        title: const Text('Create a playlist'),
        content: Form(
          key: _key,
          child: SizedBox(
            width: 370,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextFormField(
                controller: _name,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Playlist name'),
                validator: (value) => value == null || value.trim().isEmpty ? 'Give your playlist a name.' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(controller: _description, maxLines: 2, decoration: const InputDecoration(labelText: 'Description (optional)')),
              const SizedBox(height: 14),
              Align(
                alignment: Alignment.centerLeft,
                child: Text('Choose cover artwork', style: Theme.of(context).textTheme.labelLarge),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 72,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _coverOptions.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 9),
                  itemBuilder: (context, index) {
                    final option = _coverOptions[index];
                    final selected = option == _coverArt;
                    return InkWell(
                      onTap: () => setState(() => _coverArt = option),
                      borderRadius: BorderRadius.circular(11),
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(
                            color: selected ? AppColors.accent : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Artwork(path: option, size: 62, radius: 8),
                      ),
                    );
                  },
                ),
              ),
            ]),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (_key.currentState!.validate()) Navigator.pop(context, _PlaylistDraft(_name.text, _description.text, _coverArt));
            },
            child: const Text('Create'),
          ),
        ],
      );
}

import 'dart:ui';

import 'package:flutter/material.dart' hide RepeatMode;
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/animated_visualizer.dart';
import '../../core/widgets/artwork.dart';
import '../../models/track.dart';
import '../../providers/library_provider.dart';
import '../../providers/player_provider.dart';
import 'lyrics_screen.dart';
import 'queue_screen.dart';

class FullPlayerScreen extends StatefulWidget {
  const FullPlayerScreen({super.key});
  @override
  State<FullPlayerScreen> createState() => _FullPlayerScreenState();
}

class _FullPlayerScreenState extends State<FullPlayerScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _rotation;
  @override
  void initState() {
    super.initState();
    _rotation = AnimationController(vsync: this, duration: const Duration(seconds: 24))..repeat();
  }
  @override
  void dispose() { _rotation.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) =>
      Consumer2<PlayerProvider, LibraryProvider>(
        builder: (context, player, library, _) {
          final track = player.currentTrack;
          if (track == null) {
            return Scaffold(
              appBar: AppBar(),
              body: const Center(
                child: Text('Choose a track to start listening.'),
              ),
            );
          }

          final progress = player.duration.inMilliseconds == 0
              ? 0.0
              : (player.position.inMilliseconds /
                      player.duration.inMilliseconds)
                  .clamp(0.0, 1.0)
                  .toDouble();

          return Scaffold(
            body: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  track.artwork,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) =>
                      Container(color: AppColors.background),
                ),
                BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 48, sigmaY: 48),
                  child: Container(
                    color: AppColors.background.withValues(alpha: .84),
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.background.withValues(alpha: .42),
                        AppColors.background.withValues(alpha: .94),
                      ],
                    ),
                  ),
                ),
                SafeArea(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final wide = constraints.maxWidth > 720;
                      final artSize = wide
                          ? 360.0
                          : (constraints.maxWidth - 64)
                              .clamp(240.0, 410.0)
                              .toDouble();
                      return Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 4,
                            ),
                            child: Row(
                              children: [
                                IconButton(
                                  tooltip: 'Close player',
                                  onPressed: () => Navigator.pop(context),
                                  icon: const Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    size: 30,
                                  ),
                                ),
                                const Spacer(),
                                Column(
                                  children: [
                                    const Text(
                                      'NOW PLAYING',
                                      style: TextStyle(
                                        fontSize: 9,
                                        letterSpacing: 2.4,
                                        color: AppColors.muted,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      track.album,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                                const Spacer(),
                                IconButton(
                                  tooltip: 'Open queue',
                                  onPressed: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const QueueScreen(),
                                    ),
                                  ),
                                  icon: const Icon(Icons.queue_music_rounded),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: wide
                                ? Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        width: artSize,
                                        child: _recordArtwork(
                                          player,
                                          track,
                                          artSize,
                                        ),
                                      ),
                                      const SizedBox(width: 70),
                                      SizedBox(
                                        width: 380,
                                        child: _controls(
                                          context,
                                          player,
                                          library,
                                          track,
                                          progress,
                                        ),
                                      ),
                                    ],
                                  )
                                : SingleChildScrollView(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        _recordArtwork(player, track, artSize),
                                        const SizedBox(height: 30),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 28,
                                          ),
                                          child: _controls(
                                            context,
                                            player,
                                            library,
                                            track,
                                            progress,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Text(
                              'SPACE  PLAY / PAUSE     ← / →  SEEK 10 SEC',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: .35),
                                fontSize: 8,
                                letterSpacing: 1.1,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      );

  Widget _recordArtwork(PlayerProvider player, Track track, double size) => Center(child: AnimatedBuilder(animation: _rotation, builder: (_, child) => Transform.rotate(angle: player.isPlaying ? _rotation.value * 6.28318 : 0, child: child), child: Container(width: size, height: size, padding: const EdgeInsets.all(7), decoration: BoxDecoration(borderRadius: BorderRadius.circular(26), boxShadow: [BoxShadow(color: AppColors.accent.withValues(alpha: .22), blurRadius: 35, offset: const Offset(0, 18))]), child: ClipRRect(borderRadius: BorderRadius.circular(20), child: Artwork(path: track.artwork, radius: 20)))));

  Widget _controls(BuildContext context, PlayerProvider player, LibraryProvider library, Track track, double progress) {
    final liked = library.isTrackLiked(track.id);
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(track.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -.8)), const SizedBox(height: 5), Text(track.artist, style: const TextStyle(color: AppColors.muted, fontSize: 13, fontWeight: FontWeight.w600))])), IconButton(tooltip: liked ? 'Unlike track' : 'Like track', onPressed: () => library.toggleTrackLike(track.id), icon: Icon(liked ? Icons.favorite_rounded : Icons.favorite_border_rounded, color: liked ? AppColors.accent : AppColors.muted, size: 24)), PopupMenuButton<String>(onSelected: (v) {
        if (v == 'playlist') _addToPlaylist(context, track);
        if (v == 'share') _share(context, track);
        if (v == 'info') _showTrackInfo(context, track);
      }, itemBuilder: (_) => const [PopupMenuItem(value: 'playlist', child: Text('Add to playlist')), PopupMenuItem(value: 'share', child: Text('Share track info')), PopupMenuItem(value: 'info', child: Text('Track information'))]),]),
      const SizedBox(height: 18),
      Slider(value: progress, onChanged: (value) => player.seek(Duration(milliseconds: (player.duration.inMilliseconds * value).round())), min: 0, max: 1, padding: EdgeInsets.zero),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(formatDuration(player.position), style: const TextStyle(color: AppColors.muted, fontSize: 10, fontFeatures: [])), Text(formatDuration(player.duration), style: const TextStyle(color: AppColors.muted, fontSize: 10))]),
      const SizedBox(height: 15),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        IconButton(tooltip: player.shuffle ? 'Turn shuffle off' : 'Turn shuffle on', onPressed: player.toggleShuffle, icon: Icon(Icons.shuffle_rounded, color: player.shuffle ? AppColors.mint : AppColors.muted)),
        IconButton(tooltip: 'Previous track', onPressed: player.previous, icon: const Icon(Icons.skip_previous_rounded, size: 34)),
        Container(width: 68, height: 68, decoration: BoxDecoration(shape: BoxShape.circle, gradient: const LinearGradient(colors: [AppColors.accent, AppColors.accentDeep]), boxShadow: [BoxShadow(color: AppColors.accent.withValues(alpha: .3), blurRadius: 24, offset: const Offset(0, 8))]), child: IconButton(tooltip: player.isPlaying ? 'Pause' : 'Play', onPressed: player.togglePlayPause, icon: Icon(player.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, color: Colors.white, size: 38))),
        IconButton(tooltip: 'Next track', onPressed: player.next, icon: const Icon(Icons.skip_next_rounded, size: 34)),
        IconButton(tooltip: player.repeatMode == RepeatMode.off ? 'Repeat off' : player.repeatMode == RepeatMode.one ? 'Repeat one' : 'Repeat all', onPressed: player.cycleRepeatMode, icon: Icon(player.repeatMode == RepeatMode.one ? Icons.repeat_one_rounded : Icons.repeat_rounded, color: player.repeatMode == RepeatMode.off ? AppColors.muted : AppColors.mint)),
      ]),
      if (player.error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(player.error!, style: const TextStyle(color: AppColors.danger, fontSize: 11))),
      const SizedBox(height: 18),
      Row(children: [const Icon(Icons.volume_down_rounded, color: AppColors.muted, size: 18), Expanded(child: Slider(value: player.volume, onChanged: player.setVolume)), const Icon(Icons.volume_up_rounded, color: AppColors.muted, size: 18)]),
      const SizedBox(height: 16),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        TextButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LyricsScreen(track: track))), icon: const Icon(Icons.lyrics_outlined, size: 17), label: const Text('Lyrics')),
        const SizedBox(width: 12),
        TextButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const QueueScreen())), icon: const Icon(Icons.queue_music_rounded, size: 17), label: const Text('Queue')),
      ]),
      const SizedBox(height: 10),
      Center(child: AnimatedVisualizer(active: player.isPlaying, height: 18, barCount: 9)),
    ]);
  }

  void _addToPlaylist(BuildContext context, Track track) {
    showModalBottomSheet<void>(context: context, backgroundColor: AppColors.surface, showDragHandle: true, builder: (sheetContext) => Consumer<LibraryProvider>(builder: (context, library, _) => SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(18, 8, 18, 24), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Add to playlist', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)), const SizedBox(height: 12), if (library.playlists.isEmpty) const Text('Create a playlist in Your Library first.', style: TextStyle(color: AppColors.muted)), ...library.playlists.map((p) => ListTile(leading: Artwork(path: p.coverArt, size: 40, radius: 8), title: Text(p.name), trailing: const Icon(Icons.add_rounded, color: AppColors.accent), onTap: () { library.addTrackToPlaylist(p.id, track.id); Navigator.pop(sheetContext); }))])))));
  }

  Future<void> _share(BuildContext context, Track track) async {
    await Clipboard.setData(ClipboardData(text: '${track.title} — ${track.artist} · ${track.album} · DESVELO'));
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Track details copied to clipboard.')));
  }

  void _showTrackInfo(BuildContext context, Track track) {
    showModalBottomSheet<void>(context: context, backgroundColor: AppColors.surface, showDragHandle: true, builder: (sheetContext) => Padding(padding: const EdgeInsets.fromLTRB(22, 5, 22, 28), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [Artwork(path: track.artwork, size: 68), const SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(track.title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17)), Text(track.artist, style: const TextStyle(color: AppColors.muted))]))]), const SizedBox(height: 16), Text(track.description, style: const TextStyle(color: AppColors.muted, height: 1.5)), const SizedBox(height: 14), Text('${track.genre}  •  ${track.releaseYear}  •  ${track.durationLabel}', style: const TextStyle(fontSize: 11, color: AppColors.muted))])));
  }
}

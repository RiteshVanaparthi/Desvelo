import 'package:flutter/foundation.dart';

import '../models/album.dart';
import '../models/artist.dart';
import '../models/track.dart';
import '../services/catalog_service.dart';
import 'library_provider.dart';

class CatalogProvider extends ChangeNotifier {
  List<Track> get tracks => CatalogService.tracks;
  List<Album> get albums => CatalogService.albums;
  List<Artist> get artists => CatalogService.artists;

  List<Track> recommendations(LibraryProvider library) {
    final likedGenres = <String, int>{};
    for (final id in library.likedTrackIds) {
      final track = CatalogService.trackById(id);
      if (track != null) likedGenres[track.genre] = (likedGenres[track.genre] ?? 0) + 3;
    }
    for (final id in library.recentTrackIds.take(5)) {
      final track = CatalogService.trackById(id);
      if (track != null) likedGenres[track.genre] = (likedGenres[track.genre] ?? 0) + 1;
    }
    final followed = library.followedArtistIds;
    final scores = [...tracks]..sort((a, b) {
      final scoreA = (likedGenres[a.genre] ?? 0) + (followed.contains(a.artistId) ? 2 : 0);
      final scoreB = (likedGenres[b.genre] ?? 0) + (followed.contains(b.artistId) ? 2 : 0);
      return scoreB.compareTo(scoreA);
    });
    return scores;
  }
}

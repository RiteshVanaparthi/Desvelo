import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:desvelo/providers/search_provider.dart';
import 'package:desvelo/services/catalog_service.dart';

void main() {
  test('catalogue contains unique track IDs and bundled audio paths', () {
    final ids = CatalogService.tracks.map((track) => track.id).toSet();
    expect(ids.length, CatalogService.tracks.length);
    expect(CatalogService.tracks, isNotEmpty);
    for (final track in CatalogService.tracks) {
      expect(track.audioAsset.startsWith('assets/audio/'), isTrue);
      expect(track.duration.inSeconds, greaterThan(0));
      expect(File(track.audioAsset).existsSync(), isTrue);
      expect(File(track.artwork).existsSync(), isTrue);
    }
  });

  test('every album references at least one catalogue track', () {
    for (final album in CatalogService.albums) {
      expect(CatalogService.tracksForAlbum(album.id), isNotEmpty);
    }
  });

  test('catalogue search matches real track, artist, album and playlist fields', () {
    final search = SearchProvider();
    search.setQuery('neon');

    expect(search.searchTracks(CatalogService.tracks).map((t) => t.id), contains('t02'));
    expect(search.searchAlbums(CatalogService.albums).map((a) => a.id), contains('neon_coast'));
    expect(search.searchPlaylists(CatalogService.featuredPlaylists).map((p) => p.id), contains('curated_night'));

    search.setQuery('kairo');
    expect(search.searchArtists(CatalogService.artists).map((a) => a.id), contains('kairo'));

    search.dispose();
  });
}

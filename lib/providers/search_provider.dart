import 'package:flutter/foundation.dart';

import '../models/album.dart';
import '../models/artist.dart';
import '../models/track.dart';
import '../models/playlist.dart';

class SearchProvider extends ChangeNotifier {
  String _query = '';
  String _category = 'All';
  String get query => _query;
  String get category => _category;

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  void setCategory(String value) {
    _category = value;
    notifyListeners();
  }

  void clear() {
    _query = '';
    _category = 'All';
    notifyListeners();
  }

  bool _matches(String value) => value.toLowerCase().contains(_query.trim().toLowerCase());
  List<Track> searchTracks(List<Track> tracks) => tracks.where((t) => _matches('${t.title} ${t.artist} ${t.album} ${t.genre}')).toList();
  List<Artist> searchArtists(List<Artist> artists) => artists.where((a) => _matches('${a.name} ${a.genre}')).toList();
  List<Album> searchAlbums(List<Album> albums) => albums.where((a) => _matches('${a.title} ${a.artist}')).toList();
  List<Playlist> searchPlaylists(List<Playlist> playlists) => playlists.where((p) => _matches('${p.name} ${p.description}')).toList();
}

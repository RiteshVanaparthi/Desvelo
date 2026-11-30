import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/playlist.dart';

class LibraryProvider extends ChangeNotifier {
  LibraryProvider(this._prefs);
  final SharedPreferencesAsync _prefs;

  final Set<String> _likedTrackIds = {};
  final Set<String> _followedArtistIds = {};
  final Set<String> _savedAlbumIds = {};
  final List<String> _recentTrackIds = [];
  final List<String> _searchHistory = [];
  final List<Playlist> _playlists = [];
  final Map<String, int> _playCounts = {};
  Future<void> _pendingPersist = Future<void>.value();
  int _listeningSeconds = 0;

  Set<String> get likedTrackIds => Set.unmodifiable(_likedTrackIds);
  Set<String> get followedArtistIds => Set.unmodifiable(_followedArtistIds);
  Set<String> get savedAlbumIds => Set.unmodifiable(_savedAlbumIds);
  List<String> get recentTrackIds => List.unmodifiable(_recentTrackIds);
  List<String> get searchHistory => List.unmodifiable(_searchHistory);
  List<Playlist> get playlists => List.unmodifiable(_playlists);
  Map<String, int> get playCounts => Map.unmodifiable(_playCounts);
  String? get mostPlayedTrackId {
    if (_playCounts.isEmpty) return null;
    return _playCounts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }
  int get listeningSeconds => _listeningSeconds;

  Future<void> load() async {
    _likedTrackIds.clear();
    _followedArtistIds.clear();
    _savedAlbumIds.clear();
    _recentTrackIds.clear();
    _searchHistory.clear();
    _playlists.clear();
    _playCounts.clear();
    _listeningSeconds = 0;
    final raw = await _prefs.getString('desvelo.library.v1');
    if (raw != null && raw.isNotEmpty) {
      try {
        final data = jsonDecode(raw) as Map<String, dynamic>;
        _likedTrackIds.addAll((data['likedTracks'] as List<dynamic>? ?? []).cast<String>());
        _followedArtistIds.addAll((data['followedArtists'] as List<dynamic>? ?? []).cast<String>());
        _savedAlbumIds.addAll((data['savedAlbums'] as List<dynamic>? ?? []).cast<String>());
        _recentTrackIds.addAll((data['recentTracks'] as List<dynamic>? ?? []).cast<String>());
        _searchHistory.addAll((data['searchHistory'] as List<dynamic>? ?? []).cast<String>());
        _playlists.addAll((data['playlists'] as List<dynamic>? ?? [])
            .map((e) => Playlist.fromJson(e as Map<String, dynamic>)));
        _listeningSeconds = data['listeningSeconds'] as int? ?? 0;
        final counts = data['playCounts'] as Map<String, dynamic>? ?? {};
        _playCounts.addAll(counts.map((key, value) => MapEntry(key, value as int))); 
      } catch (_) {
        // A malformed local record should not prevent the catalogue from opening.
        _likedTrackIds.clear();
        _followedArtistIds.clear();
        _savedAlbumIds.clear();
        _recentTrackIds.clear();
        _searchHistory.clear();
        _playlists.clear();
        _playCounts.clear();
        _listeningSeconds = 0;
      }
    }
    notifyListeners();
  }

  bool isTrackLiked(String id) => _likedTrackIds.contains(id);
  bool isArtistFollowed(String id) => _followedArtistIds.contains(id);
  bool isAlbumSaved(String id) => _savedAlbumIds.contains(id);

  void toggleTrackLike(String id) {
    _likedTrackIds.contains(id) ? _likedTrackIds.remove(id) : _likedTrackIds.add(id);
    _changed();
  }

  void toggleArtistFollow(String id) {
    _followedArtistIds.contains(id) ? _followedArtistIds.remove(id) : _followedArtistIds.add(id);
    _changed();
  }

  void toggleAlbumSaved(String id) {
    _savedAlbumIds.contains(id) ? _savedAlbumIds.remove(id) : _savedAlbumIds.add(id);
    _changed();
  }

  void recordPlayed(String trackId) {
    _recentTrackIds.remove(trackId);
    _recentTrackIds.insert(0, trackId);
    _playCounts[trackId] = (_playCounts[trackId] ?? 0) + 1;
    if (_recentTrackIds.length > 40) _recentTrackIds.removeRange(40, _recentTrackIds.length);
    _changed();
  }

  void recordListeningSecond() {
    _listeningSeconds++;
    if (_listeningSeconds % 10 == 0) {
      notifyListeners();
      _persist();
    }
  }

  void recordSearch(String query) {
    final value = query.trim();
    if (value.isEmpty) return;
    _searchHistory.removeWhere((s) => s.toLowerCase() == value.toLowerCase());
    _searchHistory.insert(0, value);
    if (_searchHistory.length > 12) _searchHistory.removeLast();
    _changed();
  }

  void removeSearch(String query) {
    _searchHistory.remove(query);
    _changed();
  }

  void clearSearchHistory() {
    _searchHistory.clear();
    _changed();
  }

  void clearRecentlyPlayed() {
    _recentTrackIds.clear();
    _changed();
  }

  Playlist createPlaylist(String name, {String description = '', String? coverArt, List<String> trackIds = const []}) {
    final playlist = Playlist(
      id: 'pl_${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim().isEmpty ? 'New playlist' : name.trim(),
      description: description.trim(),
      coverArt: coverArt ?? 'assets/artwork/weightless.jpg',
      trackIds: List.of(trackIds),
      createdAt: DateTime.now(),
    );
    _playlists.insert(0, playlist);
    _changed();
    return playlist;
  }

  Playlist? playlistById(String id) {
    for (final playlist in _playlists) {
      if (playlist.id == id) return playlist;
    }
    return null;
  }

  void updatePlaylist(String id, {String? name, String? description, String? coverArt}) {
    final index = _playlists.indexWhere((p) => p.id == id);
    if (index < 0) return;
    final p = _playlists[index];
    _playlists[index] = p.copyWith(name: name, description: description, coverArt: coverArt);
    _changed();
  }

  void deletePlaylist(String id) {
    _playlists.removeWhere((p) => p.id == id);
    _changed();
  }

  void togglePlaylistLike(String id) {
    final index = _playlists.indexWhere((p) => p.id == id);
    if (index < 0) return;
    _playlists[index] = _playlists[index].copyWith(isLiked: !_playlists[index].isLiked);
    _changed();
  }

  void addTrackToPlaylist(String playlistId, String trackId) {
    final index = _playlists.indexWhere((p) => p.id == playlistId);
    if (index < 0) return;
    final p = _playlists[index];
    if (p.trackIds.contains(trackId)) return;
    _playlists[index] = p.copyWith(trackIds: [...p.trackIds, trackId]);
    _changed();
  }

  void removeTrackFromPlaylist(String playlistId, String trackId) {
    final index = _playlists.indexWhere((p) => p.id == playlistId);
    if (index < 0) return;
    final p = _playlists[index];
    _playlists[index] = p.copyWith(trackIds: p.trackIds.where((id) => id != trackId).toList());
    _changed();
  }

  void reorderPlaylistTrack(String playlistId, int oldIndex, int newIndex) {
    final index = _playlists.indexWhere((p) => p.id == playlistId);
    if (index < 0) return;
    final ids = List<String>.of(_playlists[index].trackIds);
    if (oldIndex < 0 || oldIndex >= ids.length) return;
    newIndex = newIndex.clamp(0, ids.length - 1).toInt();
    final moved = ids.removeAt(oldIndex);
    ids.insert(newIndex, moved);
    _playlists[index] = _playlists[index].copyWith(trackIds: ids);
    _changed();
  }

  void _changed() {
    notifyListeners();
    _persist();
  }

  void _persist() {
    final data = {
      'likedTracks': _likedTrackIds.toList(),
      'followedArtists': _followedArtistIds.toList(),
      'savedAlbums': _savedAlbumIds.toList(),
      'recentTracks': _recentTrackIds,
      'searchHistory': _searchHistory,
      'playlists': _playlists.map((p) => p.toJson()).toList(),
      'listeningSeconds': _listeningSeconds,
      'playCounts': _playCounts,
    };
    final encoded = jsonEncode(data);
    _pendingPersist = _pendingPersist
        .then((_) => _prefs.setString('desvelo.library.v1', encoded))
        .catchError((error, stackTrace) {
          developer.log(
            'Unable to persist library data.',
            error: error,
            stackTrace: stackTrace,
            name: 'desvelo.library',
          );
        });
  }
}

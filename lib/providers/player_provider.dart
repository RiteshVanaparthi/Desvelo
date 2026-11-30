import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../models/track.dart';

enum RepeatMode { off, all, one }

class PlayerProvider extends ChangeNotifier {
  final AudioPlayer _player = AudioPlayer();
  final List<StreamSubscription<dynamic>> _subscriptions = [];
  Timer? _listenTimer;
  List<Track> _queue = [];
  int _currentIndex = -1;
  bool _isPlaying = false;
  bool _isLoading = false;
  bool _shuffle = false;
  double _volume = .78;
  Duration _position = Duration.zero;
  Duration? _duration;
  RepeatMode _repeatMode = RepeatMode.off;
  String? _error;
  void Function(Track)? onTrackStarted;
  VoidCallback? onListenedSecond;
  final Random _random = Random();

  Track? get currentTrack => _currentIndex >= 0 && _currentIndex < _queue.length ? _queue[_currentIndex] : null;
  List<Track> get queue => List.unmodifiable(_queue);
  int get currentIndex => _currentIndex;
  bool get isPlaying => _isPlaying;
  bool get isLoading => _isLoading;
  bool get shuffle => _shuffle;
  double get volume => _volume;
  Duration get position => _position;
  Duration get duration => _duration ?? currentTrack?.duration ?? Duration.zero;
  RepeatMode get repeatMode => _repeatMode;
  String? get error => _error;
  bool get hasNext => _queue.length > 1 || (_currentIndex >= 0 && _currentIndex < _queue.length - 1);

  Future<void> initialize() async {
    _subscriptions.add(_player.playerStateStream.listen((state) {
      _isPlaying = state.playing;
      if (_isPlaying) {
        _startListenTimer();
      } else {
        _stopListenTimer();
      }
      notifyListeners();
    }));
    _subscriptions.add(_player.positionStream.listen((value) {
      _position = value;
      notifyListeners();
    }));
    _subscriptions.add(_player.durationStream.listen((value) {
      _duration = value;
      notifyListeners();
    }));
    _subscriptions.add(_player.processingStateStream.listen((state) {
      if (state == ProcessingState.completed) unawaited(_handleCompleted());
      _isLoading = state == ProcessingState.loading || state == ProcessingState.buffering;
      notifyListeners();
    }));
    _subscriptions.add(_player.errorStream.listen((event) {
      _error = event.message;
      _isLoading = false;
      notifyListeners();
    }));
    await _player.setVolume(_volume);
  }

  Future<void> playTrack(Track track, {List<Track>? collection}) async {
    final tracks = collection == null || collection.isEmpty ? [track] : List<Track>.of(collection);
    var index = tracks.indexWhere((t) => t.id == track.id);
    if (index < 0) {
      tracks.insert(0, track);
      index = 0;
    }
    _queue = tracks;
    await playIndex(index);
  }

  Future<void> playIndex(int index) async {
    if (index < 0 || index >= _queue.length) return;
    _currentIndex = index;
    final track = currentTrack;
    if (track == null) return;
    _isLoading = true;
    _error = null;
    _position = Duration.zero;
    _duration = track.duration;
    notifyListeners();
    try {
      await _player.setAsset(track.audioAsset);
      await _player.setVolume(_volume);
      onTrackStarted?.call(track);
      _isLoading = false;
      notifyListeners();
      unawaited(_player.play()); // Playback starts only after a user-selected action.
    } catch (e) {
      _isLoading = false;
      _error = 'This demo audio could not be loaded. Please try another track.';
      notifyListeners();
    }
  }

  Future<void> pauseForSleepTimer() async {
    if (_player.playing) await _player.pause();
  }

  Future<void> togglePlayPause() async {
    if (currentTrack == null) return;
    try {
      if (_player.playing) {
        await _player.pause();
      } else {
        if (_player.processingState == ProcessingState.completed) await _player.seek(Duration.zero);
        unawaited(_player.play());
      }
    } catch (e) {
      _error = 'Playback could not be started in this browser.';
      notifyListeners();
    }
  }

  Future<void> next() async {
    if (_queue.isEmpty || _currentIndex < 0) return;
    if (_shuffle && _queue.length > 1) {
      var candidate = _currentIndex;
      while (candidate == _currentIndex) {
        candidate = _random.nextInt(_queue.length);
      }
      await playIndex(candidate);
      return;
    }
    final nextIndex = _currentIndex + 1;
    if (nextIndex < _queue.length) {
      await playIndex(nextIndex);
    } else if (_repeatMode == RepeatMode.all && _queue.isNotEmpty) {
      await playIndex(0);
    } else {
      await _player.pause();
      await _player.seek(Duration.zero);
    }
  }

  Future<void> previous() async {
    if (_queue.isEmpty || _currentIndex < 0) return;
    if (_position > const Duration(seconds: 3)) {
      await seek(Duration.zero);
    } else if (_currentIndex > 0) {
      await playIndex(_currentIndex - 1);
    } else {
      await seek(Duration.zero);
    }
  }

  Future<void> seek(Duration value) async {
    final max = duration;
    final safe = value < Duration.zero ? Duration.zero : (value > max ? max : value);
    await _player.seek(safe);
  }

  Future<void> seekBy(Duration delta) => seek(_position + delta);

  Future<void> setVolume(double value) async {
    _volume = value.clamp(0.0, 1.0).toDouble();
    await _player.setVolume(_volume);
    notifyListeners();
  }

  void toggleShuffle() {
    _shuffle = !_shuffle;
    notifyListeners();
  }

  void cycleRepeatMode() {
    _repeatMode = RepeatMode.values[(_repeatMode.index + 1) % RepeatMode.values.length];
    notifyListeners();
  }

  void addToQueue(Track track) {
    _queue.add(track);
    if (_currentIndex < 0) unawaited(playIndex(0));
    notifyListeners();
  }

  void playNext(Track track) {
    if (_currentIndex < 0) {
      _queue.insert(0, track);
      unawaited(playIndex(0));
    } else {
      _queue.insert(_currentIndex + 1, track);
      notifyListeners();
    }
  }

  void shuffleUpcoming() {
    if (_queue.length < 2) return;
    if (_currentIndex >= 0 && _currentIndex < _queue.length) {
      final active = _queue.removeAt(_currentIndex);
      _queue.shuffle(_random);
      _queue.insert(0, active);
      _currentIndex = 0;
    } else {
      _queue.shuffle(_random);
      _currentIndex = -1;
    }
    _shuffle = true;
    notifyListeners();
  }

  void removeQueueItem(int index) {
    if (index < 0 || index >= _queue.length) return;
    if (index == _currentIndex) return; // Keep the active decoder and UI in sync.
    _queue.removeAt(index);
    if (index < _currentIndex) _currentIndex--;
    notifyListeners();
  }

  void reorderQueue(int oldIndex, int newIndex) {
    if (oldIndex < 0 || oldIndex >= _queue.length) return;
    newIndex = newIndex.clamp(0, _queue.length - 1).toInt();
    final track = _queue.removeAt(oldIndex);
    _queue.insert(newIndex, track);
    if (_currentIndex == oldIndex) {
      _currentIndex = newIndex;
    } else if (oldIndex < _currentIndex && newIndex >= _currentIndex) {
      _currentIndex--;
    } else if (oldIndex > _currentIndex && newIndex <= _currentIndex) {
      _currentIndex++;
    }
    notifyListeners();
  }

  Future<void> clearQueue() async {
    await _player.stop();
    _queue.clear();
    _currentIndex = -1;
    _position = Duration.zero;
    _duration = null;
    _isPlaying = false;
    notifyListeners();
  }

  Future<void> _handleCompleted() async {
    if (_repeatMode == RepeatMode.one) {
      await _player.seek(Duration.zero);
      unawaited(_player.play());
      return;
    }
    await next();
  }

  void _startListenTimer() {
    _listenTimer ??= Timer.periodic(const Duration(seconds: 1), (_) => onListenedSecond?.call());
  }

  void _stopListenTimer() {
    _listenTimer?.cancel();
    _listenTimer = null;
  }

  @override
  void dispose() {
    _stopListenTimer();
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    unawaited(_player.dispose());
    super.dispose();
  }
}

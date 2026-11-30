class Track {
  const Track({
    required this.id,
    required this.title,
    required this.artist,
    required this.artistId,
    required this.album,
    required this.albumId,
    required this.genre,
    required this.duration,
    required this.artwork,
    required this.audioAsset,
    required this.releaseYear,
    required this.description,
    this.mood = 'Chill',
  });

  final String id;
  final String title;
  final String artist;
  final String artistId;
  final String album;
  final String albumId;
  final String genre;
  final Duration duration;
  final String artwork;
  final String audioAsset;
  final int releaseYear;
  final String description;
  final String mood;

  String get durationLabel {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}

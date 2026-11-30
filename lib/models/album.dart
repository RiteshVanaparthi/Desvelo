class Album {
  const Album({
    required this.id,
    required this.title,
    required this.artist,
    required this.artistId,
    required this.artwork,
    required this.releaseYear,
    required this.description,
  });

  final String id;
  final String title;
  final String artist;
  final String artistId;
  final String artwork;
  final int releaseYear;
  final String description;
}

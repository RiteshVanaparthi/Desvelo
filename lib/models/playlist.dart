class Playlist {
  const Playlist({
    required this.id,
    required this.name,
    required this.description,
    required this.coverArt,
    required this.trackIds,
    required this.createdAt,
    this.isLiked = false,
  });

  final String id;
  final String name;
  final String description;
  final String coverArt;
  final List<String> trackIds;
  final DateTime createdAt;
  final bool isLiked;

  Playlist copyWith({
    String? name,
    String? description,
    String? coverArt,
    List<String>? trackIds,
    bool? isLiked,
  }) => Playlist(
        id: id,
        name: name ?? this.name,
        description: description ?? this.description,
        coverArt: coverArt ?? this.coverArt,
        trackIds: trackIds ?? this.trackIds,
        createdAt: createdAt,
        isLiked: isLiked ?? this.isLiked,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'coverArt': coverArt,
        'trackIds': trackIds,
        'createdAt': createdAt.toIso8601String(),
        'isLiked': isLiked,
      };

  factory Playlist.fromJson(Map<String, dynamic> json) => Playlist(
        id: json['id'] as String,
        name: json['name'] as String? ?? 'Untitled playlist',
        description: json['description'] as String? ?? '',
        coverArt: json['coverArt'] as String? ?? 'assets/artwork/weightless.jpg',
        trackIds: (json['trackIds'] as List<dynamic>? ?? const []).cast<String>(),
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
        isLiked: json['isLiked'] as bool? ?? false,
      );
}

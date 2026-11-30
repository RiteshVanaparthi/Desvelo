import '../models/album.dart';
import '../models/artist.dart';
import '../models/track.dart';
import '../models/playlist.dart';

class CatalogService {
  static const List<Artist> artists = [
    Artist(id: 'luma', name: 'Luma Vale', genre: 'Dream pop', bio: 'A soft-focus storyteller building shimmering worlds from delicate melodies and late-night textures.', artwork: 'assets/artwork/weightless.jpg', monthlyListeners: '2.4M'),
    Artist(id: 'kairo', name: 'Kairo', genre: 'Electronic', bio: 'Rhythmic, luminous electronic music for the spaces between midnight and morning.', artwork: 'assets/artwork/neon_coast.jpg', monthlyListeners: '1.8M'),
    Artist(id: 'solenne', name: 'Solenne', genre: 'Indie / Alternative', bio: 'Warm chords, thoughtful arrangements and a voice imagined in the glow of the blue hour.', artwork: 'assets/artwork/after_the_rain.jpg', monthlyListeners: '980K'),
    Artist(id: 'quiet_north', name: 'The Quiet North', genre: 'Ambient', bio: 'Slow-moving soundscapes made for deep focus, long drives and quiet rooms.', artwork: 'assets/artwork/blue_hour.jpg', monthlyListeners: '740K'),
    Artist(id: 'nia', name: 'Nia Bloom', genre: 'R&B', bio: 'Soulful minimalism with a gentle pulse and rich, cinematic colour.', artwork: 'assets/artwork/night_bloom.jpg', monthlyListeners: '1.1M'),
    Artist(id: 'astral', name: 'Astral Arcade', genre: 'Synthwave', bio: 'Retro-futurist synths, bright hooks and neon-lit instrumentals.', artwork: 'assets/artwork/orbiting.jpg', monthlyListeners: '620K'),
  ];

  static const List<Album> albums = [
    Album(id: 'afterglow', title: 'Afterglow', artist: 'Luma Vale', artistId: 'luma', artwork: 'assets/artwork/weightless.jpg', releaseYear: 2026, description: 'A collection of warm, weightless sketches for the last light of day.'),
    Album(id: 'neon_coast', title: 'Neon Coast', artist: 'Kairo', artistId: 'kairo', artwork: 'assets/artwork/neon_coast.jpg', releaseYear: 2026, description: 'A night-drive soundtrack of shimmering synths and soft percussion.'),
    Album(id: 'blue_hour', title: 'Blue Hour', artist: 'The Quiet North', artistId: 'quiet_north', artwork: 'assets/artwork/blue_hour.jpg', releaseYear: 2025, description: 'Slow, atmospheric pieces for moments that ask you to pause.'),
    Album(id: 'paper_moons', title: 'Paper Moons', artist: 'Solenne', artistId: 'solenne', artwork: 'assets/artwork/paper_moons.jpg', releaseYear: 2026, description: 'Intimate melodies and hopeful harmonies beneath imagined skies.'),
    Album(id: 'orbit', title: 'Orbit', artist: 'Astral Arcade', artistId: 'astral', artwork: 'assets/artwork/orbiting.jpg', releaseYear: 2025, description: 'A small universe of analogue-inspired electronic colour.'),
    Album(id: 'night_bloom', title: 'Night Bloom', artist: 'Nia Bloom', artistId: 'nia', artwork: 'assets/artwork/night_bloom.jpg', releaseYear: 2026, description: 'Quietly confident grooves with a late-night R&B atmosphere.'),
  ];

  static const List<Track> tracks = [
    Track(id: 't01', title: 'Weightless', artist: 'Luma Vale', artistId: 'luma', album: 'Afterglow', albumId: 'afterglow', genre: 'Dream pop', duration: Duration(seconds: 16), artwork: 'assets/artwork/weightless.jpg', audioAsset: 'assets/audio/weightless.wav', releaseYear: 2026, description: 'A floating instrumental built around soft arpeggios.', mood: 'Chill'),
    Track(id: 't02', title: 'Neon Coast', artist: 'Kairo', artistId: 'kairo', album: 'Neon Coast', albumId: 'neon_coast', genre: 'Electronic', duration: Duration(seconds: 16), artwork: 'assets/artwork/neon_coast.jpg', audioAsset: 'assets/audio/neon_coast.wav', releaseYear: 2026, description: 'A bright, pulsing night-drive sketch.', mood: 'Drive'),
    Track(id: 't03', title: 'After the Rain', artist: 'Luma Vale', artistId: 'luma', album: 'Afterglow', albumId: 'afterglow', genre: 'Dream pop', duration: Duration(seconds: 16), artwork: 'assets/artwork/after_the_rain.jpg', audioAsset: 'assets/audio/after_the_rain.wav', releaseYear: 2026, description: 'A reflective melody with a softened, late-night lift.', mood: 'Sad'),
    Track(id: 't04', title: 'Slow Motion', artist: 'Solenne', artistId: 'solenne', album: 'Paper Moons', albumId: 'paper_moons', genre: 'Indie', duration: Duration(seconds: 16), artwork: 'assets/artwork/slow_motion.jpg', audioAsset: 'assets/audio/slow_motion.wav', releaseYear: 2026, description: 'Soft rhythmic movement for an unhurried afternoon.', mood: 'Focus'),
    Track(id: 't05', title: 'Blue Hour', artist: 'The Quiet North', artistId: 'quiet_north', album: 'Blue Hour', albumId: 'blue_hour', genre: 'Ambient', duration: Duration(seconds: 16), artwork: 'assets/artwork/blue_hour.jpg', audioAsset: 'assets/audio/blue_hour.wav', releaseYear: 2025, description: 'A spacious ambient loop with a cool, cinematic tone.', mood: 'Sleep'),
    Track(id: 't06', title: 'Paper Moons', artist: 'Solenne', artistId: 'solenne', album: 'Paper Moons', albumId: 'paper_moons', genre: 'Indie', duration: Duration(seconds: 16), artwork: 'assets/artwork/paper_moons.jpg', audioAsset: 'assets/audio/paper_moons.wav', releaseYear: 2026, description: 'An intimate, softly glowing melodic sketch.', mood: 'Romantic'),
    Track(id: 't07', title: 'Orbiting', artist: 'Astral Arcade', artistId: 'astral', album: 'Orbit', albumId: 'orbit', genre: 'Synthwave', duration: Duration(seconds: 16), artwork: 'assets/artwork/orbiting.jpg', audioAsset: 'assets/audio/orbiting.wav', releaseYear: 2025, description: 'A playful arpeggio drifting through a retro-future sky.', mood: 'Party'),
    Track(id: 't08', title: 'Soft Focus', artist: 'Nia Bloom', artistId: 'nia', album: 'Night Bloom', albumId: 'night_bloom', genre: 'R&B', duration: Duration(seconds: 16), artwork: 'assets/artwork/soft_focus.jpg', audioAsset: 'assets/audio/soft_focus.wav', releaseYear: 2026, description: 'A gentle groove made for easing into the evening.', mood: 'Chill'),
    Track(id: 't09', title: 'Velvet Static', artist: 'Astral Arcade', artistId: 'astral', album: 'Orbit', albumId: 'orbit', genre: 'Electronic', duration: Duration(seconds: 16), artwork: 'assets/artwork/velvet_static.jpg', audioAsset: 'assets/audio/velvet_static.wav', releaseYear: 2025, description: 'A textured electronic loop with a steady pulse.', mood: 'Workout'),
    Track(id: 't10', title: 'Golden', artist: 'Kairo', artistId: 'kairo', album: 'Neon Coast', albumId: 'neon_coast', genre: 'Electronic', duration: Duration(seconds: 16), artwork: 'assets/artwork/golden.jpg', audioAsset: 'assets/audio/golden.wav', releaseYear: 2026, description: 'Warm synth tones over a bright, measured beat.', mood: 'Happy'),
    Track(id: 't11', title: 'Night Bloom', artist: 'Nia Bloom', artistId: 'nia', album: 'Night Bloom', albumId: 'night_bloom', genre: 'R&B', duration: Duration(seconds: 16), artwork: 'assets/artwork/night_bloom.jpg', audioAsset: 'assets/audio/night_bloom.wav', releaseYear: 2026, description: 'A dark, tender motif with a smooth low end.', mood: 'Romantic'),
    Track(id: 't12', title: 'Open Skies', artist: 'The Quiet North', artistId: 'quiet_north', album: 'Blue Hour', albumId: 'blue_hour', genre: 'Ambient', duration: Duration(seconds: 16), artwork: 'assets/artwork/open_skies.jpg', audioAsset: 'assets/audio/open_skies.wav', releaseYear: 2026, description: 'An expansive instrumental for open-ended thinking.', mood: 'Focus'),
  ];


  static final List<Playlist> featuredPlaylists = [
    Playlist(id: 'curated_night', name: 'Late-night drive', description: 'Neon windows, empty roads and one more song.', coverArt: 'assets/artwork/neon_coast.jpg', trackIds: ['t02', 't07', 't09', 't10'], createdAt: DateTime(2026, 1, 1)),
    Playlist(id: 'curated_focus', name: 'Soft focus', description: 'A little space to think clearly.', coverArt: 'assets/artwork/soft_focus.jpg', trackIds: ['t04', 't05', 't08', 't12'], createdAt: DateTime(2026, 1, 2)),
    Playlist(id: 'curated_sunset', name: 'Sunset on repeat', description: 'Warm tones for the golden hour.', coverArt: 'assets/artwork/after_the_rain.jpg', trackIds: ['t01', 't03', 't06', 't10'], createdAt: DateTime(2026, 1, 3)),
  ];

  static List<Track> tracksForAlbum(String id) => tracks.where((t) => t.albumId == id).toList();
  static List<Track> tracksForArtist(String id) => tracks.where((t) => t.artistId == id).toList();
  static Album? albumById(String id) {
    for (final item in albums) { if (item.id == id) return item; }
    return null;
  }
  static Artist? artistById(String id) {
    for (final item in artists) { if (item.id == id) return item; }
    return null;
  }
  static Track? trackById(String id) {
    for (final item in tracks) { if (item.id == id) return item; }
    return null;
  }
}

# DESVELO — where the stars meet the strings

A premium dark-first music player and streaming-product UI demonstration, built with Flutter and Material 3. DESVELO is designed for Flutter Web first and adapts to tablet and mobile layouts.

> **Live demo:** [Open DESVELO](https://desvelo-57932.web.app/)

> **Demo scope:** this is a self-contained academic project, not a commercial/licensed streaming service. It includes original short instrumental demo loops and original cover artwork bundled with the app. There is no paid API, remote music catalogue, or third-party account service.

## Features

- Animated splash and two-step onboarding with genre and artist taste selection.
- Local demo sign-in, sign-up, form validation, password visibility, profile editing, and sign-out.
- Responsive five-destination app shell: desktop sidebar, tablet navigation rail, and mobile bottom navigation.
- Home recommendations, recent listening, quick picks, mood shortcuts, curated playlists, albums, and artists.
- Discover collections and genre/mood exploration.
- Live catalogue search across tracks, artists, albums, and playlists, with category filters and recent-search history.
- Personal library: liked tracks, user playlists, saved albums, followed artists, recent tracks, and bundled offline demo tracks.
- Playlist create, edit, delete, like, add/remove/reorder tracks, play-all and shuffle actions.
- Album and artist detail screens, artist following, album saving, artist radio, and related catalogue navigation.
- Real local audio playback through `just_audio`: play/pause, previous/next, seek, volume, shuffle, repeat, queue, and error feedback.
- Persistent mini-player, animated full player, artwork treatment, playback visualizer (decorative, not measured from the audio signal), and queue management.
- Keyboard controls on desktop: Space toggles playback; Left/Right seek by 10 seconds. Text-entry focus is ignored.
- Lyrics screen accurately reports that no lyrics or timestamped lyric data is supplied for the original instrumental tracks.
- Local listening history and statistics, settings/theme preference, saved equalizer/quality preference, and a working sleep timer.

## Technology

- Flutter / Dart, Material 3
- Provider (`ChangeNotifier`) for authentication, catalogue, player, search, library, and settings state
- `just_audio` for asset playback
- `shared_preferences` (`SharedPreferencesAsync`) for local preferences and library persistence
- `google_fonts` (Manrope) for typography

## Project layout

```text
lib/
  main.dart
  app.dart
  core/
    constants/       Design tokens and app constants
    theme/           Light and dark Material 3 themes
    utils/           Formatting helpers
    widgets/         Artwork, cards, buttons, mini-player, visualizer
  features/
    splash/ onboarding/ authentication/
    home/ discover/ search/ library/
    player/ playlists/ albums/ artists/
    profile/ settings/
  models/             Track, artist, album, playlist
  providers/          Provider state and persistence
  services/           Static local catalogue
assets/
  audio/              Original 16-second WAV demo loops
  artwork/            Original album/track cover art
web/                  Flutter Web entry point and manifest
test/                  Catalogue integrity tests
```

## Requirements

- Flutter SDK with Dart **3.13.0 or newer** (the Dart constraint is declared in `pubspec.yaml`).
- A browser for Flutter Web (Chrome is used below).
- Internet is not required for playback or cover art after dependencies have been fetched. Google Fonts may fetch Manrope on first use; Flutter's fallback font is used when the font cannot be retrieved.

## Run locally

From the project root:

```bash
flutter pub get
flutter run -d chrome
```

If your Flutter installation does not yet have Web enabled:

```bash
flutter config --enable-web
flutter devices
```

Run quality checks:

```bash
flutter analyze
flutter test
flutter build web --release
```

To run on Android/iOS, generate the platform folders with your local Flutter SDK (the source bundle focuses on Web and does not include generated native runner projects):

```bash
flutter create --platforms=android,ios .
```

to update the website:
```bash
flutter pub get
flutter build web --release
firebase deploy --only hosting
```

Then follow Flutter's normal device-specific setup. The Web project entry files are already included.

## Audio and artwork attribution

The 12 `.wav` audio assets and 12 `.jpg` cover assets in `assets/` were created specifically for this DESVELO academic demo. The sounds are short synthetic instrumental loop sketches (16 seconds each), not commercial recordings, not ripped from streaming services, and not claimed to be full-length songs. No external audio URLs are used. The playback engine loads local Flutter bundle assets, so sample audio is available offline and avoids third-party audio CORS dependencies.

## Important implementation notes and limitations

- **Authentication is local demo authentication.** It validates form input and stores a demo display name/email and signed-in flag. It does not authenticate an identity, hash/store a password, send a reset email, or secure an account. Do not enter a real password.
- **Audio is real, but the catalogue is sample content.** Playback, seeking, volume, queue, shuffle, and repeat are wired to `just_audio`; the bundled loops are only 16 seconds long. This is a UI/player demonstration, not a licensed subscription catalogue.
- **Lyrics:** the bundled tracks are instrumentals and have no lyric/timing files. The lyrics screen intentionally states that synchronized lyrics are unavailable rather than inventing them.
- **Equalizer, crossfade, and quality:** selected values persist as preferences. They do not perform DSP equalization, crossfade, or alter the encoded audio quality in this Web demo. The audio source remains the same local WAV asset.
- **Offline tab:** the tab lists all bundled sample tracks because those assets ship with the app; it is not a user-managed download manager.
- **Sleep timer:** runs in the open app session and pauses playback at its selected duration. It is not restored after a browser/app restart.
- **Screenshots:** runtime screenshots are not included in this repository yet.
- Validation completed with Flutter 3.47.9 and Dart 3.13.7: `flutter analyze`, `flutter test`, and `flutter build web --release` all pass.

## First-run demonstration path

1. Open DESVELO in Chrome. The animated splash leads to onboarding.
2. Choose genres and artists, or tap **Skip**.
3. Use **Explore demo mode** on the sign-in screen. No real credentials are needed.
4. Play a track from Home or Discover. The mini-player appears and the full player opens when tapped.
5. Like tracks, follow artists, save albums, create a playlist, add tracks, and verify that the library survives a reload.
6. Open Queue, reorder upcoming tracks, and test shuffle/repeat/seek/volume.
7. Visit Profile and Settings to view locally collected listening stats, theme, saved playback preferences, and sleep timer.

## Dependencies

See `pubspec.yaml` for pinned compatible version ranges. The project uses no API keys, cloud database, or paid service.

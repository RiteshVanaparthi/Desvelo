import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/widgets/artwork.dart';
import '../../core/widgets/primary_button.dart';
import '../../models/artist.dart';
import '../../providers/library_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/catalog_service.dart';
import '../authentication/auth_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0;
  final Set<String> _genres = {'Electronic', 'Indie'};
  final Set<String> _artists = {'luma', 'kairo'};

  static const genres = ['Pop', 'Rock', 'Hip-Hop', 'Classical', 'Electronic', 'Jazz', 'Indie', 'Lo-fi', 'R&B', 'Ambient', 'Synthwave', 'Dream pop'];

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: RadialGradient(center: Alignment.topRight, radius: 1.1, colors: [Color(0xFF2A1D46), AppColors.background, AppColors.background])),
          child: SafeArea(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 760), child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [const Icon(Icons.graphic_eq_rounded, color: AppColors.accent), const SizedBox(width: 8), const Text('DESVELO', style: TextStyle(letterSpacing: 2.5, fontWeight: FontWeight.w900)), const Spacer(), TextButton(onPressed: _finish, child: const Text('Skip'))]),
              const SizedBox(height: 26),
              Row(children: [Expanded(child: _stepIndicator(0)), const SizedBox(width: 8), Expanded(child: _stepIndicator(1))]),
              const SizedBox(height: 32),
              Text(_step == 0 ? 'What moves you?' : 'Who’s on your wavelength?', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -1)),
              const SizedBox(height: 10),
              Text(_step == 0 ? 'Choose a few sounds you love. We’ll tune your first recommendations around them.' : 'Pick a few artists to follow. You can always change this later.', style: const TextStyle(color: AppColors.muted, height: 1.5)),
              const SizedBox(height: 28),
              Expanded(child: _step == 0 ? _genreGrid() : _artistGrid()),
              const SizedBox(height: 18),
              PrimaryButton(label: _step == 0 ? 'Continue' : 'Build my listening space', icon: Icons.arrow_forward_rounded, onPressed: () {
                if (_step == 0) {
                  setState(() => _step = 1);
                } else {
                  _finish();
                }
              }),
              const SizedBox(height: 10),
              Center(child: Text(_step == 0 ? '1 of 2  •  Your taste, your rules' : '2 of 2  •  Your artists, your universe', style: const TextStyle(color: AppColors.muted, fontSize: 11))),
            ]),
          )))),
        ),
      );

  Widget _stepIndicator(int index) => AnimatedContainer(duration: const Duration(milliseconds: 220), height: 4, decoration: BoxDecoration(color: index <= _step ? AppColors.accent : AppColors.surfaceHigh, borderRadius: BorderRadius.circular(8)));

  Widget _genreGrid() => LayoutBuilder(builder: (context, constraints) {
        final columns = constraints.maxWidth > 580 ? 3 : 2;
        return GridView.builder(
          itemCount: genres.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: columns, mainAxisExtent: 58, crossAxisSpacing: 10, mainAxisSpacing: 10),
          itemBuilder: (context, index) {
            final genre = genres[index]; final selected = _genres.contains(genre);
            return InkWell(onTap: () => setState(() => selected ? _genres.remove(genre) : _genres.add(genre)), borderRadius: BorderRadius.circular(14), child: AnimatedContainer(duration: const Duration(milliseconds: 180), padding: const EdgeInsets.symmetric(horizontal: 15), decoration: BoxDecoration(color: selected ? AppColors.accent.withValues(alpha: .17) : AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: selected ? AppColors.accent.withValues(alpha: .7) : AppColors.border)), child: Row(children: [Expanded(child: Text(genre, style: TextStyle(fontWeight: FontWeight.w700, color: selected ? Colors.white : AppColors.muted))), Icon(selected ? Icons.check_circle_rounded : Icons.circle_outlined, color: selected ? AppColors.accent : AppColors.muted, size: 19)])));
          },
        );
      });

  Widget _artistGrid() => GridView.builder(
        itemCount: CatalogService.artists.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 1.08, crossAxisSpacing: 14, mainAxisSpacing: 16),
        itemBuilder: (context, index) {
          final Artist artist = CatalogService.artists[index]; final selected = _artists.contains(artist.id);
          return InkWell(onTap: () => setState(() => selected ? _artists.remove(artist.id) : _artists.add(artist.id)), borderRadius: BorderRadius.circular(18), child: AnimatedContainer(duration: const Duration(milliseconds: 180), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: selected ? AppColors.accent : AppColors.border)), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Stack(children: [Artwork(path: artist.artwork, size: 78, radius: 100), if (selected) const Positioned(right: 0, bottom: 0, child: CircleAvatar(radius: 12, backgroundColor: AppColors.accent, child: Icon(Icons.check, color: Colors.white, size: 15)))]), const SizedBox(height: 9), Text(artist.name, style: const TextStyle(fontWeight: FontWeight.w800)), Text(artist.genre, style: const TextStyle(color: AppColors.muted, fontSize: 11))])));
        },
      );

  Future<void> _finish() async {
    final settings = context.read<SettingsProvider>();
    final library = context.read<LibraryProvider>();
    await settings.saveTaste(_genres.toList(), _artists.toList());
    for (final id in _artists) {
      if (!library.isArtistFollowed(id)) library.toggleArtistFollow(id);
    }
    await settings.completeOnboarding();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const AuthScreen()));
  }
}

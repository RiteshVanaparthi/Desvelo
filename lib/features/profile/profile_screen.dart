import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/artwork.dart';
import '../../core/widgets/section_header.dart';
import '../../providers/auth_provider.dart';
import '../../providers/library_provider.dart';
import '../../services/catalog_service.dart';
import '../authentication/auth_screen.dart';
import '../settings/settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) => Consumer2<AuthProvider, LibraryProvider>(builder: (context, auth, library, _) {
        final topId = library.mostPlayedTrackId;
        final topTrack = topId == null ? null : CatalogService.trackById(topId);
        return Scaffold(
          body: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(24, 24, 24, 42), child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 860), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('YOUR PROFILE', style: TextStyle(color: AppColors.accent, fontSize: 10, letterSpacing: 2.2, fontWeight: FontWeight.w900)), const SizedBox(height: 5), Text('Your listening life.', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -.8))])), IconButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())), tooltip: 'Settings', icon: const Icon(Icons.settings_outlined))]),
            const SizedBox(height: 24),
            Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)), child: Row(children: [CircleAvatar(radius: 34, backgroundColor: AppColors.accent.withValues(alpha: .2), child: Text(auth.displayName.isEmpty ? 'D' : auth.displayName[0].toUpperCase(), style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w900, fontSize: 25))), const SizedBox(width: 16), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(auth.displayName, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17)), const SizedBox(height: 3), Text(auth.email, style: const TextStyle(color: AppColors.muted, fontSize: 11)), const SizedBox(height: 6), const Text('DESVELO LISTENER  •  LOCAL DEMO ACCOUNT', style: TextStyle(color: AppColors.accent, letterSpacing: 1.2, fontWeight: FontWeight.w900, fontSize: 8))])), TextButton(onPressed: () => _editProfile(context, auth.displayName, auth.email), child: const Text('Edit'))])),
            const SizedBox(height: 28),
            const SectionHeader(title: 'Your listening stats', subtitle: 'Collected locally on this device'),
            LayoutBuilder(builder: (context, constraints) {
              final columns = constraints.maxWidth > 600 ? 4 : 2;
              final width = (constraints.maxWidth - (columns - 1) * 10) / columns;
              return Wrap(spacing: 10, runSpacing: 10, children: [
                _StatCard(width: width, icon: Icons.headphones_rounded, label: 'Listening time', value: formatListeningTime(library.listeningSeconds)),
                _StatCard(width: width, icon: Icons.favorite_rounded, label: 'Liked tracks', value: '${library.likedTrackIds.length}'),
                _StatCard(width: width, icon: Icons.people_alt_rounded, label: 'Following', value: '${library.followedArtistIds.length}'),
                _StatCard(width: width, icon: Icons.queue_music_rounded, label: 'Playlists', value: '${library.playlists.length}'),
              ]);
            }),
            const SizedBox(height: 28),
            if (topTrack != null) ...[
              const SectionHeader(title: 'Most played track'),
              Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)), child: Row(children: [Artwork(path: topTrack.artwork, size: 54, radius: 10), const SizedBox(width: 13), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(topTrack.title, style: const TextStyle(fontWeight: FontWeight.w900)), Text(topTrack.artist, style: const TextStyle(color: AppColors.muted, fontSize: 11))])), Text('${library.playCounts[topTrack.id] ?? 0} plays', style: const TextStyle(color: AppColors.accent, fontSize: 11, fontWeight: FontWeight.w800))])),
              const SizedBox(height: 26),
            ],
            const SectionHeader(title: 'Account & preferences'),
            _SettingsLink(icon: Icons.tune_rounded, title: 'Playback & appearance', subtitle: 'Theme, audio preferences and sleep timer', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()))),
            _SettingsLink(icon: Icons.delete_sweep_outlined, title: 'Clear listening history', subtitle: 'Remove recent tracks from this device', onTap: () => _confirmClear(context, 'Clear listening history?', 'Your recently played list will be cleared.', library.clearRecentlyPlayed)),
            _SettingsLink(icon: Icons.manage_search_rounded, title: 'Clear search history', subtitle: 'Remove recent searches from this device', onTap: () => _confirmClear(context, 'Clear search history?', 'Your recent search terms will be removed.', library.clearSearchHistory)),
            const SizedBox(height: 18),
            SizedBox(width: double.infinity, child: OutlinedButton.icon(onPressed: () async {
              await auth.signOut();
              if (context.mounted) Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const AuthScreen()), (_) => false);
            }, icon: const Icon(Icons.logout_rounded, color: AppColors.danger), label: const Text('Sign out', style: TextStyle(color: AppColors.danger)), style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0x55FF718B)), padding: const EdgeInsets.symmetric(vertical: 14)))),
          ]))))),
        );
      });
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.width, required this.icon, required this.label, required this.value});
  final double width; final IconData icon; final String label; final String value;
  @override
  Widget build(BuildContext context) => Container(width: width, padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(15), border: Border.all(color: AppColors.border)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: AppColors.accent, size: 19), const SizedBox(height: 12), Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20)), const SizedBox(height: 2), Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 10))]));
}

class _SettingsLink extends StatelessWidget {
  const _SettingsLink({required this.icon, required this.title, required this.subtitle, required this.onTap});
  final IconData icon; final String title; final String subtitle; final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => ListTile(contentPadding: const EdgeInsets.symmetric(vertical: 5, horizontal: 4), leading: Container(width: 40, height: 40, decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: AppColors.accent, size: 19)), title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)), subtitle: Text(subtitle, style: const TextStyle(color: AppColors.muted, fontSize: 10.5)), trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.muted), onTap: onTap);
}

Future<void> _confirmClear(BuildContext context, String title, String message, VoidCallback clear) async {
  final confirm = await showDialog<bool>(context: context, builder: (dialogContext) => AlertDialog(title: Text(title), content: Text(message), actions: [TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Clear'))]));
  if (confirm == true) clear();
}

Future<void> _editProfile(BuildContext context, String name, String email) async {
  final nameController = TextEditingController(text: name);
  final emailController = TextEditingController(text: email);
  final formKey = GlobalKey<FormState>();

  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Edit profile'),
      content: SizedBox(
        width: 360,
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (value) => value == null || value.trim().length < 2
                    ? 'Enter your name.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (value) => RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                        .hasMatch(value?.trim() ?? '')
                    ? null
                    : 'Enter a valid email.',
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (formKey.currentState!.validate()) {
              Navigator.pop(dialogContext, true);
            }
          },
          child: const Text('Save'),
        ),
      ],
    ),
  );

  if (result == true && context.mounted) {
    await context.read<AuthProvider>().updateProfile(
      nameController.text,
      emailController.text,
    );
  }
  nameController.dispose();
  emailController.dispose();
}

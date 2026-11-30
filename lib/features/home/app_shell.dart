import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/widgets/mini_player.dart';
import '../../providers/player_provider.dart';
import '../discover/discover_screen.dart';
import '../library/library_screen.dart';
import '../profile/profile_screen.dart';
import '../player/queue_screen.dart';
import '../search/search_screen.dart';
import 'home_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selected = 0;
  late final List<Widget> _pages = [
    HomeScreen(onOpenSearch: () => _select(2), onOpenProfile: () => _select(4)),
    const DiscoverScreen(),
    const SearchScreen(),
    const LibraryScreen(),
    const ProfileScreen(),
  ];

  void _select(int index) => setState(() => _selected = index);

  @override
  Widget build(BuildContext context) => Focus(
    autofocus: true,
    onKeyEvent: (node, event) {
      if (event is! KeyDownEvent) return KeyEventResult.ignored;
      final focusContext = FocusManager.instance.primaryFocus?.context;
      if (focusContext != null &&
          focusContext.findAncestorWidgetOfExactType<EditableText>() != null) {
        return KeyEventResult.ignored;
      }
      final player = context.read<PlayerProvider>();
      if (event.logicalKey == LogicalKeyboardKey.space) {
        player.togglePlayPause();
        return KeyEventResult.handled;
      }
      if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
        player.seekBy(const Duration(seconds: -10));
        return KeyEventResult.handled;
      }
      if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
        player.seekBy(const Duration(seconds: 10));
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    },
    child: LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        if (width >= 1120) return _desktopLayout();
        if (width >= 720) return _tabletLayout();
        return _mobileLayout();
      },
    ),
  );

  Widget _desktopLayout() => Scaffold(
    body: Row(
      children: [
        _DesktopSidebar(selected: _selected, onSelect: _select),
        Expanded(
          child: Column(
            children: [
              Expanded(
                child: IndexedStack(index: _selected, children: _pages),
              ),
              const MiniPlayer(),
            ],
          ),
        ),
        if (MediaQuery.sizeOf(context).width >= 1480) const _RightPanel(),
      ],
    ),
  );

  Widget _tabletLayout() => Scaffold(
    body: Row(
      children: [
        NavigationRail(
          selectedIndex: _selected,
          onDestinationSelected: _select,
          labelType: NavigationRailLabelType.all,
          minWidth: 76,
          destinations: const [
            NavigationRailDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: Text('Home'),
            ),
            NavigationRailDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(Icons.explore_rounded),
              label: Text('Discover'),
            ),
            NavigationRailDestination(
              icon: Icon(Icons.search_rounded),
              label: Text('Search'),
            ),
            NavigationRailDestination(
              icon: Icon(Icons.library_music_outlined),
              selectedIcon: Icon(Icons.library_music_rounded),
              label: Text('Library'),
            ),
            NavigationRailDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: Text('Profile'),
            ),
          ],
        ),
        Expanded(
          child: Column(
            children: [
              Expanded(
                child: IndexedStack(index: _selected, children: _pages),
              ),
              const MiniPlayer(compact: true),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _mobileLayout() => Scaffold(
    body: Column(
      children: [
        Expanded(
          child: IndexedStack(index: _selected, children: _pages),
        ),
        const MiniPlayer(compact: true),
        NavigationBar(
          height: 68,
          selectedIndex: _selected,
          onDestinationSelected: _select,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(Icons.explore_rounded),
              label: 'Discover',
            ),
            NavigationDestination(
              icon: Icon(Icons.search_rounded),
              label: 'Search',
            ),
            NavigationDestination(
              icon: Icon(Icons.library_music_outlined),
              selectedIcon: Icon(Icons.library_music_rounded),
              label: 'Library',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ],
    ),
  );
}

class _DesktopSidebar extends StatelessWidget {
  const _DesktopSidebar({required this.selected, required this.onSelect});
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) => Container(
    width: 232,
    decoration: const BoxDecoration(
      color: AppColors.backgroundSoft,
      border: Border(right: BorderSide(color: AppColors.border)),
    ),
    child: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 14, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              button: true,
              label: 'Go to home',
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => onSelect(0),
                  borderRadius: BorderRadius.circular(13),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [AppColors.accent, AppColors.accentBlue],
                            ),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: const Icon(
                            Icons.graphic_eq_rounded,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'DESVELO',
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                letterSpacing: 2.2,
                                fontSize: 15,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'where the stars meet the strings',
                              style: TextStyle(
                                color: AppColors.muted,
                                fontSize: 8,
                                letterSpacing: .2,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 44),
            const Padding(
              padding: EdgeInsets.only(left: 12, bottom: 12),
              child: Text(
                'MENU',
                style: TextStyle(
                  color: AppColors.muted,
                  letterSpacing: 1.8,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            _navItem(0, Icons.home_outlined, Icons.home_rounded, 'Home'),
            _navItem(
              1,
              Icons.explore_outlined,
              Icons.explore_rounded,
              'Discover',
            ),
            _navItem(2, Icons.search_rounded, Icons.search_rounded, 'Search'),
            _navItem(
              3,
              Icons.library_music_outlined,
              Icons.library_music_rounded,
              'Your library',
            ),
            const SizedBox(height: 28),
            const Padding(
              padding: EdgeInsets.only(left: 12, bottom: 12),
              child: Text(
                'PERSONAL',
                style: TextStyle(
                  color: AppColors.muted,
                  letterSpacing: 1.8,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            _navItem(
              4,
              Icons.person_outline_rounded,
              Icons.person_rounded,
              'Profile & settings',
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.auto_awesome_rounded, color: AppColors.accent),
                  SizedBox(height: 10),
                  Text(
                    'Your sound, your universe.',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Discover a new orbit every day.',
                    style: TextStyle(
                      color: AppColors.muted,
                      fontSize: 10,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _navItem(int index, IconData icon, IconData activeIcon, String label) {
    final selectedNow = selected == index;
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Material(
        color: selectedNow
            ? AppColors.accent.withValues(alpha: .13)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: () => onSelect(index),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
            child: Row(
              children: [
                Icon(
                  selectedNow ? activeIcon : icon,
                  size: 19,
                  color: selectedNow ? AppColors.accent : AppColors.muted,
                ),
                const SizedBox(width: 13),
                Text(
                  label,
                  style: TextStyle(
                    color: selectedNow ? AppColors.text : AppColors.muted,
                    fontSize: 12.5,
                    fontWeight: selectedNow ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RightPanel extends StatelessWidget {
  const _RightPanel();
  @override
  Widget build(BuildContext context) => Container(
    width: 260,
    decoration: const BoxDecoration(
      color: AppColors.backgroundSoft,
      border: Border(left: BorderSide(color: AppColors.border)),
    ),
    padding: const EdgeInsets.all(20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'YOUR SPACE',
          style: TextStyle(
            color: AppColors.muted,
            letterSpacing: 1.7,
            fontWeight: FontWeight.w800,
            fontSize: 9,
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'Up next',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 4),
        const Text(
          'A little preview of what’s coming.',
          style: TextStyle(color: AppColors.muted, fontSize: 11),
        ),
        const SizedBox(height: 18),
        Expanded(
          child: Consumer<PlayerProvider>(
            builder: (context, player, _) => player.queue.isEmpty
                ? const Center(
                    child: Text(
                      'Your queue is quiet.',
                      style: TextStyle(color: AppColors.muted),
                    ),
                  )
                : ListView.builder(
                    itemCount: player.queue.length,
                    itemBuilder: (context, index) {
                      final track = player.queue[index];
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(
                            track.artwork,
                            width: 38,
                            height: 38,
                            fit: BoxFit.cover,
                          ),
                        ),
                        title: Text(
                          track.title,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          track.artist,
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.muted,
                          ),
                        ),
                        onTap: () => player.playIndex(index),
                      );
                    },
                  ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const QueueScreen()),
            ),
            icon: const Icon(Icons.queue_music_rounded),
            label: const Text('Open queue'),
          ),
        ),
      ],
    ),
  );
}

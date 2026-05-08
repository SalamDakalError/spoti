// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:spoti/providers/player_provider.dart';
import 'package:spoti/data/song_repository.dart';
import 'package:spoti/widgets/section_header.dart';
import 'package:spoti/widgets/quick_access_grid.dart';
import 'package:spoti/widgets/horizontal_song_row.dart';
import 'package:spoti/widgets/song_tile.dart';
import 'package:spoti/widgets/horizontal_playlist_row.dart';
import 'package:spoti/models/playlist.dart';
import 'package:spoti/widgets/playlist_card.dart';
import 'package:spoti/widgets/shimmer_loading.dart';
import 'package:spoti/screens/settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isFirstLoad = true;

  @override
  void initState() {
    super.initState();
    _simulateLoading();
  }

  Future<void> _simulateLoading() async {
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() => _isFirstLoad = false);
    }
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  void _showSettings(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SettingsScreen()),
    );
  }

  Widget _buildSettingsTile(IconData icon, String title) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.spotifyGray),
      title: Text(title, style: const TextStyle(fontSize: 14)),
      trailing: const Icon(Icons.chevron_right, color: AppTheme.spotifyGray),
      onTap: () {},
    );
  }

  void _showNotifications(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.spotifySurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "What's New",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.music_note, color: AppTheme.spotifyGreen),
              title: const Text("New music from Ex Battalion"),
              subtitle: const Text("Check out their latest hits!"),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.playlist_play, color: AppTheme.spotifyGreen),
              title: const Text("Weekly Mix Updated"),
              subtitle: const Text("Fresh tunes just for you"),
              onTap: () => Navigator.pop(context),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final playerProvider = context.watch<PlayerProvider>();
    final recentlyPlayed = playerProvider.recentlyPlayed;
    final playlists = playerProvider.playlists;
    
    // Mocking some sections for the prompt
    final jumpBackIn = playlists.isNotEmpty ? playlists.take(5).toList() : [
       Playlist(id: 'mock1', name: 'Chill Vibes', description: 'Relaxing music', songs: SongRepository.allSongs.sublist(0, 3), coverPath: 'assets/images/Hayaan Mo Sila.png'),
       Playlist(id: 'mock2', name: 'Workout', description: 'Get pumped', songs: SongRepository.allSongs.sublist(3, 6), coverPath: 'assets/images/No Games.png'),
    ];
    
    final newReleases = SongRepository.allSongs.take(5).toList();

    if (_isFirstLoad) {
      return Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 52, 16, 12),
                child: ShimmerLoading(
                  child: Row(
                    children: [
                      const CircleAvatar(radius: 18, backgroundColor: Colors.white),
                      const SizedBox(width: 12),
                      Container(width: 120, height: 24, color: Colors.white),
                    ],
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 3,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) => ShimmerLoading(child: ShimmerLoading.quickAccessItem()),
                  childCount: 6,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 24),
                  ShimmerLoading(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 16),
                      child: Container(width: 150, height: 20, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const NeverScrollableScrollPhysics(),
                    child: Row(
                      children: List.generate(3, (index) => ShimmerLoading(child: ShimmerLoading.card())),
                    ),
                  ),
                ],
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => ShimmerLoading(child: ShimmerLoading.songTile()),
                childCount: 5,
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 52, 16, 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => _showSettings(context),
                    child: const CircleAvatar(
                      radius: 18,
                      backgroundColor: AppTheme.spotifyDimGray,
                      child: Text('U', style: TextStyle(color: Colors.white, fontSize: 14)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _getGreeting(),
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.notifications_none_rounded, color: AppTheme.spotifyGray),
                    onPressed: () => _showNotifications(context),
                  ),
                  IconButton(
                    icon: const Icon(Icons.history_rounded, color: AppTheme.spotifyGray),
                    onPressed: () {},
                  ),
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: const Icon(Icons.settings_outlined, color: AppTheme.spotifyGray),
                    onPressed: () => _showSettings(context),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  _buildFilterChip('All', isSelected: true),
                  const SizedBox(width: 8),
                  _buildFilterChip('Music'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Podcasts'),
                ],
              ),
            ),
          ),
          const SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            sliver: SliverToBoxAdapter(child: QuickAccessGrid()),
          ),
          if (recentlyPlayed.isNotEmpty)
            SliverToBoxAdapter(
              child: Column(
                children: [
                  SectionHeader(title: 'Recently played', onAction: () {}),
                  HorizontalSongRow(songs: recentlyPlayed),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          SliverToBoxAdapter(
            child: Column(
              children: [
                SectionHeader(title: 'Jump back in', onAction: () {}),
                HorizontalPlaylistRow(playlists: jumpBackIn),
                const SizedBox(height: 16),
                SectionHeader(title: 'New releases', onAction: () {}),
                HorizontalSongRow(songs: newReleases),
                const SizedBox(height: 16),
                SectionHeader(
                  title: 'All songs',
                  actionLabel: '${SongRepository.allSongs.length} songs',
                ),
              ],
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => SongTile(
                song: SongRepository.allSongs[index],
                index: index,
                allSongs: SongRepository.allSongs,
              ),
              childCount: SongRepository.allSongs.length,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, {bool isSelected = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isSelected ? AppTheme.spotifyGreen : AppTheme.spotifyElevated,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          color: Colors.white,
        ),
      ),
    );
  }
}

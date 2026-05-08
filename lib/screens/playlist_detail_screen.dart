// lib/screens/playlist_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:palette_generator/palette_generator.dart';
import 'package:provider/provider.dart';
import 'package:spoti/models/playlist.dart';
import 'package:spoti/models/song.dart';
import 'package:spoti/providers/player_provider.dart';
import 'package:spoti/theme/app_theme.dart';
import 'package:spoti/widgets/song_tile.dart';

class PlaylistDetailScreen extends StatefulWidget {
  final Playlist playlist;

  const PlaylistDetailScreen({super.key, required this.playlist});

  @override
  State<PlaylistDetailScreen> createState() => _PlaylistDetailScreenState();
}

class _PlaylistDetailScreenState extends State<PlaylistDetailScreen> {
  Color _dominantColor = AppTheme.spotifyElevated;
  bool _isLoadingColor = true;

  @override
  void initState() {
    super.initState();
    _updatePalette();
  }

  Future<void> _updatePalette() async {
    if (widget.playlist.coverPath != null) {
      final palette = await PaletteGenerator.fromImageProvider(
        AssetImage(widget.playlist.coverPath!),
      );
      if (mounted) {
        setState(() {
          _dominantColor = palette.dominantColor?.color ?? AppTheme.spotifyElevated;
          _isLoadingColor = false;
        });
      }
    } else {
      setState(() => _isLoadingColor = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(),
          _buildHeader(),
          _buildActionButtons(),
          _buildSongList(),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 0,
      pinned: true,
      backgroundColor: _dominantColor.withOpacity(0.8),
      title: Text(widget.playlist.name),
      actions: [
        IconButton(icon: const Icon(Icons.favorite_border), onPressed: () {}),
        IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
      ],
    );
  }

  Widget _buildHeader() {
    return SliverToBoxAdapter(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_dominantColor, AppTheme.spotifyDarkBase],
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 40),
            Center(
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.5),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: widget.playlist.coverPath != null
                    ? Image.asset(widget.playlist.coverPath!, fit: BoxFit.cover)
                    : const Icon(Icons.music_note, size: 100),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              widget.playlist.name,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              widget.playlist.description,
              style: const TextStyle(color: AppTheme.spotifyGray, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.favorite, color: AppTheme.spotifyGreen, size: 16),
                const SizedBox(width: 4),
                Text(
                  'Spotify • ${widget.playlist.songs.length} songs',
                  style: const TextStyle(color: AppTheme.spotifyGray, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.shuffle, color: AppTheme.spotifyGray),
              onPressed: () {},
            ),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.more_horiz, color: AppTheme.spotifyGray),
              onPressed: () {},
            ),
            const SizedBox(width: 16),
            CircleAvatar(
              radius: 28,
              backgroundColor: AppTheme.spotifyGreen,
              child: IconButton(
                icon: const Icon(Icons.play_arrow, color: Colors.black, size: 32),
                onPressed: () {
                  if (widget.playlist.songs.isNotEmpty) {
                    context.read<PlayerProvider>().playSong(
                      widget.playlist.songs.first,
                      queue: widget.playlist.songs,
                      index: 0,
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSongList() {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final song = widget.playlist.songs[index];
          return SongTile(
            song: song,
            index: index,
            allSongs: widget.playlist.songs,
          );
        },
        childCount: widget.playlist.songs.length,
      ),
    );
  }
}

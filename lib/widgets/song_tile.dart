// lib/widgets/song_tile.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:spoti/models/song.dart';
import 'package:spoti/providers/player_provider.dart';
import 'package:spoti/theme/app_theme.dart';
import 'package:spoti/utils/duration_formatter.dart';
import 'package:spoti/widgets/equalizer_bars.dart';

class SongTile extends StatelessWidget {
  final Song song;
  final int index;
  final List<Song> allSongs;

  const SongTile({
    super.key,
    required this.song,
    required this.index,
    required this.allSongs,
  });

  @override
  Widget build(BuildContext context) {
    return Selector<PlayerProvider, (String?, bool)>(
      selector: (_, p) => (p.currentSong?.id, p.isPlaying),
      builder: (context, data, _) {
        final currentSongId = data.$1;
        final isPlaying = data.$2;
        final isCurrentSong = currentSongId == song.id;

        return InkWell(
          onTap: () {
            context.read<PlayerProvider>().playSong(
                  song,
                  queue: allSongs,
                  index: index,
                );
          },
          splashColor: AppTheme.spotifyDimGray.withValues(alpha: 0.3),
          highlightColor: AppTheme.spotifyHighlight,
          child: Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Image.asset(
                        song.coverPath,
                        width: 48,
                        height: 48,
                        fit: BoxFit.cover,
                      ),
                    ),
                    if (isCurrentSong && isPlaying)
                      Positioned.fill(
                        child: Container(
                          color: Colors.black54,
                          child: const Center(
                            child: EqualizerBars(),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        song.title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isCurrentSong ? AppTheme.spotifyGreen : AppTheme.spotifyWhite,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${song.artist} • ${song.album}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.spotifyGray,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  formatDuration(song.duration),
                  style: const TextStyle(fontSize: 11, color: AppTheme.spotifyGray),
                ),
                const SizedBox(width: 4),
                IconButton(
                  icon: const Icon(Icons.more_vert_rounded, size: 20, color: AppTheme.spotifyGray),
                  onPressed: () => _showSongOptions(context),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSongOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _SongOptionsSheet(song: song),
    );
  }
}

class _SongOptionsSheet extends StatelessWidget {
  final Song song;
  const _SongOptionsSheet({required this.song});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<PlayerProvider>();
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.spotifyElevated,
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.spotifyDimGray,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Image.asset(song.coverPath, width: 56, height: 56, fit: BoxFit.cover),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(song.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      Text(song.artist, style: const TextStyle(fontSize: 12, color: AppTheme.spotifyGray)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: AppTheme.spotifyDimGray, height: 24),
          _buildOption(Icons.queue_music_rounded, 'Add to queue', () {
            provider.addToQueue(song);
            Navigator.pop(context);
          }),
          _buildOption(Icons.favorite_border, 'Save to Liked Songs', () {
            provider.toggleLike(song.id);
            Navigator.pop(context);
          }),
          _buildOption(Icons.playlist_add_rounded, 'Add to playlist', () {
            Navigator.pop(context);
            _showAddToPlaylist(context, provider);
          }),
          _buildOption(Icons.note_add_rounded, 'Add/Edit Song Note', () {
            Navigator.pop(context);
            _showSongNoteDialog(context, provider);
          }),
          _buildOption(Icons.person_rounded, 'View artist', () => Navigator.pop(context)),
          _buildOption(Icons.album_rounded, 'View album', () => Navigator.pop(context)),
          _buildOption(Icons.share_rounded, 'Share', () => Navigator.pop(context)),
        ],
      ),
    );
  }

  void _showAddToPlaylist(BuildContext context, PlayerProvider provider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.spotifyElevated,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text('Add to Playlist', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
          if (provider.playlists.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text('No playlists created yet.', style: TextStyle(color: AppTheme.spotifyGray)),
            ),
          ...provider.playlists.map((playlist) => ListTile(
            leading: const Icon(Icons.playlist_play_rounded),
            title: Text(playlist.name),
            onTap: () {
              provider.addSongToPlaylist(playlist.id, song);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Added to ${playlist.name}'))
              );
            },
          )),
        ],
      ),
    );
  }

  void _showSongNoteDialog(BuildContext context, PlayerProvider provider) {
    final controller = TextEditingController(text: provider.getNote(song.id));
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.spotifyElevated,
        title: Text('Note for ${song.title}'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'Enter your thoughts on this song...'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL', style: TextStyle(color: AppTheme.spotifyGray)),
          ),
          TextButton(
            onPressed: () {
              provider.setNote(song.id, controller.text);
              Navigator.pop(context);
            },
            child: const Text('SAVE', style: TextStyle(color: AppTheme.spotifyGreen)),
          ),
        ],
      ),
    );
  }

  Widget _buildOption(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.spotifyGray),
      title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 14)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
      onTap: onTap,
    );
  }
}

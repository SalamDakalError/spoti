// lib/widgets/quick_access_grid.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:spoti/data/song_repository.dart';
import 'package:spoti/providers/player_provider.dart';
import 'package:spoti/theme/app_theme.dart';

class QuickAccessGrid extends StatelessWidget {
  const QuickAccessGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final recentSongs = SongRepository.recentlyPlayed.take(6).toList();

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 3.0,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      ),
      itemCount: recentSongs.length,
      itemBuilder: (context, index) {
        final song = recentSongs[index];
        return _QuickAccessTile(song: song, index: index, songs: recentSongs);
      },
    );
  }
}

class _QuickAccessTile extends StatefulWidget {
  final dynamic song;
  final int index;
  final List<dynamic> songs;

  const _QuickAccessTile({required this.song, required this.index, required this.songs});

  @override
  State<_QuickAccessTile> createState() => _QuickAccessTileState();
}

class _QuickAccessTileState extends State<_QuickAccessTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: InkWell(
        onTap: () {
          context.read<PlayerProvider>().playSong(
            widget.song,
            queue: widget.songs.cast(),
            index: widget.index,
          );
        },
        borderRadius: BorderRadius.circular(4),
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.spotifyElevated,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(4),
                  bottomLeft: Radius.circular(4),
                ),
                child: Image.asset(
                  widget.song.coverPath,
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.song.title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (_isHovered)
                Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.spotifyGreen,
                    ),
                    child: const Icon(Icons.play_arrow, color: Colors.black, size: 24),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

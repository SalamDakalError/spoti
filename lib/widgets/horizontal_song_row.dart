// lib/widgets/horizontal_song_row.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:spoti/models/song.dart';
import 'package:spoti/providers/player_provider.dart';
import 'package:spoti/theme/app_theme.dart';

class HorizontalSongRow extends StatelessWidget {
  final List<Song> songs;

  const HorizontalSongRow({super.key, required this.songs});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 210,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: songs.length,
        itemBuilder: (context, index) {
          final song = songs[index];
          return GestureDetector(
            onTap: () {
              context.read<PlayerProvider>().playSong(
                song,
                queue: songs,
                index: index,
              );
            },
            child: Container(
              width: 150,
              margin: const EdgeInsets.only(right: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      song.coverPath,
                      width: 150,
                      height: 150,
                      fit: BoxFit.cover,
                      cacheWidth: 400,
                      cacheHeight: 400,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    song.title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    song.artist,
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
          );
        },
      ),
    );
  }
}

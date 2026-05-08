// lib/widgets/playlist_card.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:spoti/models/playlist.dart';
import 'package:spoti/providers/player_provider.dart';
import 'package:spoti/screens/playlist_detail_screen.dart';
import 'package:spoti/theme/app_theme.dart';

class PlaylistCard extends StatefulWidget {
  final Playlist playlist;

  const PlaylistCard({super.key, required this.playlist});

  @override
  State<PlaylistCard> createState() => _PlaylistCardState();
}

class _PlaylistCardState extends State<PlaylistCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PlaylistDetailScreen(playlist: widget.playlist),
            ),
          );
        },
        onLongPress: () => setState(() => _isHovered = true),
        child: Container(
          width: 150,
          margin: const EdgeInsets.only(right: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: widget.playlist.coverPath != null
                        ? Image.asset(
                            widget.playlist.coverPath!,
                            width: 150,
                            height: 150,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            width: 150,
                            height: 150,
                            color: AppTheme.spotifyElevated,
                            child: const Icon(Icons.music_note, size: 50),
                          ),
                  ),
                  if (_isHovered)
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: Container(
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppTheme.spotifyGreen,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.play_arrow, color: Colors.black),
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
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                widget.playlist.name,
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
                widget.playlist.description,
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
      ),
    );
  }
}

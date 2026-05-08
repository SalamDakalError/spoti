// lib/widgets/horizontal_playlist_row.dart
import 'package:flutter/material.dart';
import 'package:spoti/models/playlist.dart';
import 'package:spoti/widgets/playlist_card.dart';

class HorizontalPlaylistRow extends StatelessWidget {
  final List<Playlist> playlists;

  const HorizontalPlaylistRow({super.key, required this.playlists});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 210,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: playlists.length,
        itemBuilder: (context, index) {
          return PlaylistCard(playlist: playlists[index]);
        },
      ),
    );
  }
}

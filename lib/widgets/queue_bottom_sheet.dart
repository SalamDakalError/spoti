// lib/widgets/queue_bottom_sheet.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:spoti/providers/player_provider.dart';
import 'package:spoti/theme/app_theme.dart';
import 'package:spoti/widgets/song_tile.dart';

class QueueBottomSheet extends StatelessWidget {
  const QueueBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      minChildSize: 0.4,
      builder: (context, controller) {
        return Container(
          decoration: const BoxDecoration(
            color: AppTheme.spotifyElevated,
            borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.spotifyDimGray,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Next in queue',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Consumer<PlayerProvider>(
                  builder: (context, provider, _) {
                    final currentSong = provider.currentSong;
                    final upcoming = provider.upcomingQueue;

                    return ListView.builder(
                      controller: controller,
                      itemCount: (currentSong != null ? 1 : 0) + (upcoming.isNotEmpty ? upcoming.length + 1 : 0),
                      itemBuilder: (context, index) {
                        if (currentSong != null && index == 0) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                child: Text('Now playing', style: TextStyle(fontSize: 12, color: AppTheme.spotifyGray)),
                              ),
                              SongTile(
                                song: currentSong,
                                index: provider.currentIndex,
                                allSongs: provider.queue,
                              ),
                            ],
                          );
                        }

                        if (upcoming.isNotEmpty) {
                          final upcomingIndex = currentSong != null ? index - 1 : index;
                          if (upcomingIndex == 0) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              child: Text('Next up', style: TextStyle(fontSize: 12, color: AppTheme.spotifyGray)),
                            );
                          }
                          
                          final song = upcoming[upcomingIndex - 1];
                          final actualIndex = provider.currentIndex + upcomingIndex;
                          
                          return SongTile(
                            song: song,
                            index: actualIndex,
                            allSongs: provider.queue,
                          );
                        }
                        
                        return const SizedBox.shrink();
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

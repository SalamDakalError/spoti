// lib/widgets/now_playing_controls.dart
import 'package:flutter/material.dart' hide RepeatMode;
import 'package:provider/provider.dart';
import 'package:spoti/providers/player_provider.dart';
import 'package:spoti/theme/app_theme.dart';

class NowPlayingControls extends StatelessWidget {
  const NowPlayingControls({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PlayerProvider>();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildShuffleButton(provider),
          IconButton(
            icon: const Icon(Icons.skip_previous_rounded, size: 44),
            onPressed: () => provider.skipPrevious(),
          ),
          _buildPlayPauseButton(provider),
          IconButton(
            icon: const Icon(Icons.skip_next_rounded, size: 44),
            onPressed: () => provider.skipNext(),
          ),
          _buildRepeatButton(provider),
        ],
      ),
    );
  }

  Widget _buildShuffleButton(PlayerProvider provider) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: Icon(
            Icons.shuffle_rounded,
            size: 24,
            color: provider.isShuffling ? AppTheme.spotifyGreen : AppTheme.spotifyGray,
          ),
          onPressed: () => provider.toggleShuffle(),
        ),
        if (provider.isShuffling)
          Container(
            width: 4,
            height: 4,
            decoration: const BoxDecoration(
              color: AppTheme.spotifyGreen,
              shape: BoxShape.circle,
            ),
          ),
      ],
    );
  }

  Widget _buildRepeatButton(PlayerProvider provider) {
    IconData icon;
    Color color;
    bool showDot = provider.repeatMode != RepeatMode.off;

    switch (provider.repeatMode) {
      case RepeatMode.off:
        icon = Icons.repeat_rounded;
        color = AppTheme.spotifyGray;
        break;
      case RepeatMode.all:
        icon = Icons.repeat_rounded;
        color = AppTheme.spotifyGreen;
        break;
      case RepeatMode.one:
        icon = Icons.repeat_one_rounded;
        color = AppTheme.spotifyGreen;
        break;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: Icon(icon, size: 24, color: color),
          onPressed: () => provider.cycleRepeat(),
        ),
        if (showDot)
          Container(
            width: 4,
            height: 4,
            decoration: const BoxDecoration(
              color: AppTheme.spotifyGreen,
              shape: BoxShape.circle,
            ),
          ),
      ],
    );
  }

  Widget _buildPlayPauseButton(PlayerProvider provider) {
    return GestureDetector(
      onTap: () => provider.togglePlayPause(),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: provider.isLoading
            ? const SizedBox(
                width: 80,
                height: 80,
                child: Center(
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                ),
              )
            : Icon(
                provider.isPlaying
                    ? Icons.pause_circle_filled_rounded
                    : Icons.play_circle_filled_rounded,
                size: 80,
                key: ValueKey(provider.isPlaying),
              ),
      ),
    );
  }
}

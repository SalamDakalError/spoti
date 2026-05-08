// lib/widgets/mini_player.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:spoti/providers/player_provider.dart';
import 'package:spoti/screens/now_playing_screen.dart';
import 'package:spoti/theme/app_theme.dart';

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<PlayerProvider, (bool, bool)>(
      selector: (_, p) => (p.currentSong != null, p.isLoading),
      builder: (context, data, _) {
        final hasSong = data.$1;
        if (!hasSong) return const SizedBox.shrink();

        return GestureDetector(
          onTap: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (context) => const FractionallySizedBox(
                heightFactor: 1.0,
                child: NowPlayingScreen(),
              ),
            );
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildProgressBar(),
              Container(
                height: 62,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: const BoxDecoration(
                  color: AppTheme.spotifyElevated,
                ),
                child: Row(
                  children: [
                    _buildAlbumArt(),
                    const SizedBox(width: 12),
                    const Expanded(child: _SongInfo()),
                    const _PlayerControls(),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProgressBar() {
    return Selector<PlayerProvider, (Duration, Duration)>(
      selector: (_, p) => (p.position, p.total),
      builder: (context, data, _) {
        final position = data.$1;
        final total = data.$2;
        final progress = total.inMilliseconds > 0 ? position.inMilliseconds / total.inMilliseconds : 0.0;

        return SizedBox(
          height: 2,
          child: LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            backgroundColor: AppTheme.spotifyDimGray,
            valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.spotifyWhite),
          ),
        );
      },
    );
  }

  Widget _buildAlbumArt() {
    return Selector<PlayerProvider, String?>(
      selector: (_, p) => p.currentSong?.coverPath,
      builder: (context, coverPath, _) {
        if (coverPath == null) return const SizedBox(width: 48, height: 48);
        return ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Image.asset(
            coverPath,
            width: 48,
            height: 48,
            fit: BoxFit.cover,
          ),
        );
      },
    );
  }
}

class _SongInfo extends StatelessWidget {
  const _SongInfo();

  @override
  Widget build(BuildContext context) {
    return Selector<PlayerProvider, (String, String)>(
      selector: (_, p) => (p.currentSong?.title ?? '', p.currentSong?.artist ?? ''),
      builder: (context, data, _) {
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              data.$1,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              data.$2,
              style: const TextStyle(fontSize: 12, color: AppTheme.spotifyGray),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        );
      },
    );
  }
}

class _PlayerControls extends StatelessWidget {
  const _PlayerControls();

  @override
  Widget build(BuildContext context) {
    final provider = context.read<PlayerProvider>();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Selector<PlayerProvider, bool>(
          selector: (_, p) => p.isLiked(p.currentSong?.id ?? ''),
          builder: (context, isLiked, _) {
            return IconButton(
              icon: Icon(
                isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: isLiked ? AppTheme.spotifyGreen : Colors.white,
                size: 22,
              ),
              onPressed: () {
                final id = provider.currentSong?.id;
                if (id != null) provider.toggleLike(id);
              },
            );
          },
        ),
        Selector<PlayerProvider, bool>(
          selector: (_, p) => p.isPlaying,
          builder: (context, isPlaying, _) {
            return IconButton(
              icon: Icon(
                isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                color: Colors.white,
                size: 28,
              ),
              onPressed: () => provider.togglePlayPause(),
            );
          },
        ),
      ],
    );
  }
}

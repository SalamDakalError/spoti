// lib/screens/now_playing_screen.dart
import 'package:flutter/material.dart' hide RepeatMode;
import 'package:provider/provider.dart';
import 'package:spoti/providers/player_provider.dart';
import 'package:spoti/theme/app_theme.dart';
import 'package:spoti/widgets/now_playing_controls.dart';
import 'package:spoti/widgets/animated_album_art.dart';
import 'package:spoti/widgets/progress_bar.dart';
import 'package:spoti/widgets/lyrics_view.dart';
import 'package:spoti/widgets/queue_bottom_sheet.dart';
import 'package:spoti/models/song.dart';

class NowPlayingScreen extends StatelessWidget {
  const NowPlayingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final song = context.select((PlayerProvider p) => p.currentSong);

    if (song == null) return const Scaffold();

    return Scaffold(
      body: GestureDetector(
        onVerticalDragEnd: (details) {
          if (details.primaryVelocity != null && details.primaryVelocity! > 500) {
            Navigator.pop(context);
          }
        },
        child: Selector<PlayerProvider, (Color, bool)>(
          selector: (_, p) => (p.dominantColor, p.showLyrics),
          builder: (context, data, child) {
            final dominantColor = data.$1;
            final showLyrics = data.$2;
            return TweenAnimationBuilder<Color?>(
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeInOut,
              tween: ColorTween(begin: AppTheme.spotifyDarkBase, end: dominantColor),
              builder: (context, color, child) {
                return Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        (color ?? AppTheme.spotifyGreen).withOpacity(showLyrics ? 0.92 : 0.8),
                        AppTheme.spotifyDarkBase,
                      ],
                      stops: const [0.0, 0.6],
                    ),
                  ),
                  child: child,
                );
              },
              child: child,
            );
          },
          child: SafeArea(
            child: Column(
              children: [
                _buildTopBar(context, song.album),
                Expanded(
                  child: Selector<PlayerProvider, bool>(
                    selector: (_, p) => p.showLyrics,
                    builder: (context, showLyrics, _) {
                      return AnimatedSwitcher(
                        duration: const Duration(milliseconds: 400),
                        transitionBuilder: (child, animation) => FadeTransition(
                          opacity: animation,
                          child: child,
                        ),
                        child: showLyrics
                            ? _buildLyricsMode(context)
                            : _buildPlayerMode(context, song),
                      );
                    },
                  ),
                ),
                const _BottomActionRow(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, String albumName) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 32),
            onPressed: () => Navigator.pop(context),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'PLAYING FROM ALBUM',
                style: TextStyle(
                  fontSize: 10,
                  color: AppTheme.spotifyGray,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w400,
                ),
              ),
              Text(
                albumName,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.more_horiz_rounded, size: 28),
            onPressed: () => _showTopOptions(context),
          ),
        ],
      ),
    );
  }

  void _showTopOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.spotifyElevated,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.timer_outlined),
            title: const Text('Sleep Timer'),
            onTap: () {
              Navigator.pop(context);
              // Implementation of sleep timer dialog here or in PlayerProvider
            },
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('View Artist'),
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerMode(BuildContext context, Song song) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        key: const ValueKey('player_mode'),
        children: [
          const Spacer(),
          const AnimatedAlbumArt(),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      song.title,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      song.artist,
                      style: const TextStyle(fontSize: 16, color: AppTheme.spotifyGray),
                    ),
                  ],
                ),
              ),
              const _LikeButton(),
            ],
          ),
          const SizedBox(height: 16),
          const CustomProgressBar(),
          const NowPlayingControls(),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _buildLyricsMode(BuildContext context) {
    return const LyricsView(key: ValueKey('lyrics_mode'));
  }
}

class _LikeButton extends StatelessWidget {
  const _LikeButton();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PlayerProvider>();
    final isLiked = provider.isLiked(provider.currentSong?.id ?? '');
    return IconButton(
      icon: Icon(
        isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
        color: isLiked ? AppTheme.spotifyGreen : Colors.white,
        size: 30,
      ),
      onPressed: () {
        final id = provider.currentSong?.id;
        if (id != null) provider.toggleLike(id);
      },
    );
  }
}

class _BottomActionRow extends StatelessWidget {
  const _BottomActionRow();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.lyrics_outlined, size: 20),
            onPressed: () => context.read<PlayerProvider>().toggleLyrics(),
          ),
          IconButton(
            icon: const Icon(Icons.queue_music_rounded, size: 20),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => const QueueBottomSheet(),
              );
            },
          ),
        ],
      ),
    );
  }
}

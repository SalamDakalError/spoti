// lib/widgets/animated_album_art.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:spoti/providers/player_provider.dart';

class AnimatedAlbumArt extends StatelessWidget {
  const AnimatedAlbumArt({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    
    return Selector<PlayerProvider, (String?, bool)>(
      selector: (_, p) => (p.currentSong?.coverPath, p.isPlaying),
      builder: (context, data, _) {
        final coverPath = data.$1;
        final isPlaying = data.$2;

        if (coverPath == null) return const SizedBox.shrink();

        return GestureDetector(
          onHorizontalDragEnd: (details) {
            if (details.primaryVelocity == null) return;
            if (details.primaryVelocity! < -300) {
              context.read<PlayerProvider>().skipNext();
            } else if (details.primaryVelocity! > 300) {
              context.read<PlayerProvider>().skipPrevious();
            }
          },
          child: AnimatedScale(
            scale: isPlaying ? 1.0 : 0.88,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: RepaintBoundary(
              child: Container(
                width: screenWidth - 48,
                height: screenWidth - 48,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black45,
                      blurRadius: 24,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    coverPath,
                    fit: BoxFit.cover,
                    cacheWidth: 800,
                    cacheHeight: 800,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: context.read<PlayerProvider>().dominantColor,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// lib/widgets/lyrics_view.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:spoti/models/lyric_line.dart';
import 'package:spoti/providers/player_provider.dart';

class LyricsView extends StatefulWidget {
  const LyricsView({super.key});

  @override
  State<LyricsView> createState() => _LyricsViewState();
}

class _LyricsViewState extends State<LyricsView> {
  final ScrollController _scrollController = ScrollController();
  static const double _lineHeight = 52.0;
  static const double _viewportCenter = 0.4;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToLine(int index, int total) {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final targetOffset = (index * _lineHeight) -
        (_scrollController.position.viewportDimension * _viewportCenter);
    final clampedOffset = targetOffset.clamp(0.0, maxScroll);
    _scrollController.animateTo(
      clampedOffset,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Selector<PlayerProvider, (List<LyricLine>, int)>(
      selector: (_, p) => (p.currentLyrics, p.currentLyricIndex),
      builder: (context, data, _) {
        final lyrics = data.$1;
        final currentIndex = data.$2;

        WidgetsBinding.instance.addPostFrameCallback((_) {
          _scrollToLine(currentIndex, lyrics.length);
        });

        if (lyrics.isEmpty) {
          return Center(
            child: Text(
              'No lyrics available',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.4),
                fontSize: 16,
              ),
            ),
          );
        }

        return RepaintBoundary(
          child: ListView.builder(
            controller: _scrollController,
            padding: EdgeInsets.symmetric(
              horizontal: 24,
              vertical: MediaQuery.of(context).size.height * 0.3,
            ),
            itemCount: lyrics.length,
            itemBuilder: (context, index) {
              final isPast = index < currentIndex;
              final isCurrent = index == currentIndex;
              final isEmpty = lyrics[index].text.isEmpty;

              if (isEmpty) return const SizedBox(height: 24);

              return GestureDetector(
                onTap: () {
                  context.read<PlayerProvider>().seekTo(lyrics[index].timestamp);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  height: _lineHeight,
                  alignment: Alignment.centerLeft,
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    style: TextStyle(
                      fontSize: isCurrent ? 26 : 20,
                      fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w600,
                      color: isCurrent
                          ? Colors.white
                          : isPast
                              ? Colors.white.withValues(alpha: 0.35)
                              : Colors.white.withValues(alpha: 0.25),
                      height: 1.3,
                    ),
                    child: Text(
                      lyrics[index].text,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

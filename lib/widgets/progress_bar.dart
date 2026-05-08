// lib/widgets/progress_bar.dart
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:spoti/providers/player_provider.dart';
import 'package:spoti/theme/app_theme.dart';
import 'package:spoti/utils/duration_formatter.dart';

class ProgressBar extends StatefulWidget {
  const ProgressBar({super.key});

  @override
  State<ProgressBar> createState() => _ProgressBarState();
}

class _ProgressBarState extends State<ProgressBar> {
  bool _isDragging = false;
  double _dragValue = 0.0;

  @override
  Widget build(BuildContext context) {
    return Selector<PlayerProvider, (Duration, Duration)>(
      selector: (_, p) => (p.position, p.total),
      builder: (context, data, _) {
        final position = data.$1;
        final total = data.$2;
        
        final double maxVal = max(1.0, total.inMilliseconds.toDouble());
        final double currentVal = _isDragging 
            ? _dragValue 
            : position.inMilliseconds.toDouble().clamp(0.0, maxVal);

        return Column(
          children: [
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: AppTheme.spotifyWhite,
                inactiveTrackColor: AppTheme.spotifyDimGray,
                thumbColor: AppTheme.spotifyWhite,
                overlayColor: Colors.transparent,
                trackHeight: 3.0,
                thumbShape: const RoundSliderThumbShape(
                  enabledThumbRadius: 6,
                  pressedElevation: 0,
                ),
              ),
              child: Slider(
                value: currentVal,
                min: 0.0,
                max: maxVal,
                onChangeStart: (v) {
                  setState(() {
                    _isDragging = true;
                    _dragValue = v;
                  });
                  context.read<PlayerProvider>().beginSliderDrag();
                },
                onChanged: (v) {
                  setState(() {
                    _dragValue = v;
                  });
                  context.read<PlayerProvider>().updatePositionPreview(
                    Duration(milliseconds: v.toInt()),
                  );
                },
                onChangeEnd: (v) {
                  setState(() {
                    _isDragging = false;
                  });
                  context.read<PlayerProvider>().endSliderDrag(
                    Duration(milliseconds: v.toInt()),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    formatDuration(Duration(milliseconds: currentVal.toInt())),
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.spotifyGray,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text(
                    '-${formatDuration(Duration(milliseconds: (maxVal - currentVal).toInt()))}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.spotifyGray,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

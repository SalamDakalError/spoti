import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:spoti/theme/app_theme.dart';

class ShimmerLoading extends StatelessWidget {
  final Widget child;
  const ShimmerLoading({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppTheme.spotifyElevated,
      highlightColor: AppTheme.spotifyDimGray,
      child: child,
    );
  }

  static Widget songTile() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(width: 140, height: 12, color: Colors.white),
              const SizedBox(height: 8),
              Container(width: 80, height: 10, color: Colors.white),
            ],
          ),
        ],
      ),
    );
  }

  static Widget card() {
    return Container(
      width: 150,
      margin: const EdgeInsets.only(left: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(height: 12),
          Container(width: 100, height: 12, color: Colors.white),
          const SizedBox(height: 8),
          Container(width: 60, height: 10, color: Colors.white),
        ],
      ),
    );
  }

  static Widget quickAccessItem() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}

// lib/utils/duration_formatter.dart
import 'package:spoti/models/song.dart';

String formatDuration(Duration d) {
  if (d == Duration.zero) return '0:00';
  final m = d.inMinutes.remainder(60);
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$m:$s';
}

String formatTotalDuration(List<Song> songs) {
  final total = songs.fold(Duration.zero, (acc, s) => acc + s.duration);
  final h = total.inHours;
  final m = total.inMinutes.remainder(60);
  if (h > 0) return '$h hr $m min';
  return '$m min';
}

// lib/models/song.dart
class Song {
  final String id;
  final String title;
  final String artist;
  final String album;
  final String audioPath;
  final String coverPath;
  final Duration duration;

  const Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.audioPath,
    required this.coverPath,
    required this.duration,
  });
}

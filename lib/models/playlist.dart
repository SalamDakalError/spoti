// lib/models/playlist.dart
import 'package:spoti/models/song.dart';

class Playlist {
  final String id;
  final String name;
  final String description;
  final List<Song> songs;

  Playlist({
    required this.id,
    required this.name,
    required this.description,
    this.songs = const [],
  });

  String? get coverPath => songs.isNotEmpty ? songs.first.coverPath : null;

  Playlist copyWith({
    String? name,
    String? description,
    List<Song>? songs,
  }) {
    return Playlist(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      songs: songs ?? this.songs,
    );
  }
}

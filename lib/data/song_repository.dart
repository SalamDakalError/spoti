// lib/data/song_repository.dart
import 'package:spoti/models/song.dart';

class SongRepository {
  static const List<Song> allSongs = [
    Song(
      id: '1',
      title: 'Hayaan Mo Sila',
      artist: 'Ex Battalion',
      album: 'Ex Battalion Classics',
      audioPath: 'assets/audio/Hayaan Mo Sila.mp3',
      coverPath: 'assets/images/Hayaan Mo Sila.png',
      duration: Duration(minutes: 3, seconds: 57),
    ),
    Song(
      id: '2',
      title: 'No Games',
      artist: 'Ex Battalion',
      album: 'Ex Battalion Classics',
      audioPath: 'assets/audio/No Games.mp3',
      coverPath: 'assets/images/No Games.png',
      duration: Duration(minutes: 4, seconds: 12),
    ),
    Song(
      id: '3',
      title: 'Ikaw Kase',
      artist: 'Ex Battalion',
      album: 'Ex Battalion Classics',
      audioPath: 'assets/audio/Ikaw Kase.mp3',
      coverPath: 'assets/images/Ikaw Kase.png',
      duration: Duration(minutes: 4, seconds: 28),
    ),
    Song(
      id: '4',
      title: 'Nandyan Agad Ako',
      artist: 'Ex Battalion',
      album: 'Ex Battalion Classics',
      audioPath: 'assets/audio/Nandyan Agad Ako.mp3',
      coverPath: 'assets/images/Nandyan Agad Ako.png',
      duration: Duration(minutes: 4, seconds: 40),
    ),
    Song(
      id: '5',
      title: 'Follow My Lead',
      artist: 'Ex Battalion',
      album: 'Ex Battalion Classics',
      audioPath: 'assets/audio/Follow My Lead.mp3',
      coverPath: 'assets/images/Follow My Lead.png',
      duration: Duration(minutes: 3, seconds: 52),
    ),
    Song(
      id: '6',
      title: 'Tell Me',
      artist: 'Ex Battalion',
      album: 'Ex Battalion Classics',
      audioPath: 'assets/audio/Tell Me.mp3',
      coverPath: 'assets/images/Tell Me.png',
      duration: Duration(minutes: 3, seconds: 45),
    ),
    Song(
      id: '7',
      title: 'Since Day One',
      artist: 'Ex Battalion',
      album: 'Ex Battalion Classics',
      audioPath: 'assets/audio/Since Day One.mp3',
      coverPath: 'assets/images/Since Day One.png',
      duration: Duration(minutes: 4, seconds: 15),
    ),
    Song(
      id: '8',
      title: 'Come With Me',
      artist: 'Ex Battalion',
      album: 'Ex Battalion Classics',
      audioPath: 'assets/audio/Come With Me.mp3',
      coverPath: 'assets/images/Come With Me.png',
      duration: Duration(minutes: 3, seconds: 30),
    ),
    Song(
      id: '9',
      title: 'Fallin',
      artist: 'Ex Battalion',
      album: 'Ex Battalion Classics',
      audioPath: 'assets/audio/Fallin.mp3',
      coverPath: 'assets/images/Fallin.png',
      duration: Duration(minutes: 4, seconds: 05),
    ),
    Song(
      id: '10',
      title: 'Kung Tayo',
      artist: 'Ex Battalion',
      album: 'Ex Battalion Classics',
      audioPath: 'assets/audio/Kung Tayo.mp3',
      coverPath: 'assets/images/Kung Tayo.png',
      duration: Duration(minutes: 3, seconds: 48),
    ),
    Song(
      id: '11',
      title: 'Kakaiba',
      artist: 'Ex Battalion',
      album: 'Ex Battalion Classics',
      audioPath: 'assets/audio/Kakaiba.mp3',
      coverPath: 'assets/images/Kakaiba.png',
      duration: Duration(minutes: 4, seconds: 20),
    ),
    Song(
      id: '12',
      title: 'Ginalingan',
      artist: 'Ex Battalion',
      album: 'Ex Battalion Classics',
      audioPath: 'assets/audio/Ginalingan.mp3',
      coverPath: 'assets/images/Ginalingan.png',
      duration: Duration(minutes: 3, seconds: 55),
    ),
  ];

  static List<Song> get recentlyPlayed => allSongs.take(6).toList();
  static List<Song> get madeForYou => allSongs.reversed.toList();
  static List<Song> get topSongs => allSongs.sublist(0, 5);
}

// lib/providers/player_provider.dart
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:audio_session/audio_session.dart';
import 'package:palette_generator/palette_generator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spoti/models/song.dart';
import 'package:spoti/models/lyric_line.dart';
import 'package:spoti/models/playlist.dart';
import 'package:spoti/data/lyrics_repository.dart';

enum RepeatMode { off, all, one }

class PlayerProvider extends ChangeNotifier {
  final AudioPlayer _player = AudioPlayer();
  SharedPreferences? _prefs;
  
  List<Song> _originalQueue = [];
  List<Song> _queue = [];
  int _currentIndex = -1;
  bool _isPlaying = false;
  bool _isLoading = false;
  bool _isShuffling = false;
  RepeatMode _repeatMode = RepeatMode.off;
  Duration _position = Duration.zero;
  Duration _total = Duration.zero;
  Color _dominantColor = const Color(0xFF1DB954);
  final Set<String> _likedSongIds = {};
  bool _isDraggingSlider = false;

  // Playlists
  final List<Playlist> _playlists = [];
  
  // Recently Played
  final List<Song> _recentlyPlayed = [];

  // Sleep Timer
  Timer? _sleepTimer;
  int _sleepTimerSecondsRemaining = 0;
  final StreamController<int> _sleepTimerStreamController = StreamController<int>.broadcast();

  // Song Notes
  final Map<String, String> _songNotes = {};

  // Lyrics State
  List<LyricLine> _currentLyrics = [];
  int _currentLyricIndex = 0;
  bool _showLyrics = false;

  // Getters
  AudioPlayer get player => _player;
  List<Song> get queue => _queue;
  int get currentIndex => _currentIndex;
  bool get isPlaying => _isPlaying;
  bool get isLoading => _isLoading;
  bool get isShuffling => _isShuffling;
  RepeatMode get repeatMode => _repeatMode;
  Duration get position => _position;
  Duration get total => _total;
  Color get dominantColor => _dominantColor;
  Set<String> get likedSongIds => _likedSongIds;
  List<Playlist> get playlists => _playlists;
  List<Song> get recentlyPlayed => _recentlyPlayed;
  Stream<int> get sleepTimerStream => _sleepTimerStreamController.stream;
  int get sleepTimerSecondsRemaining => _sleepTimerSecondsRemaining;
  List<LyricLine> get currentLyrics => _currentLyrics;
  int get currentLyricIndex => _currentLyricIndex;
  bool get showLyrics => _showLyrics;

  PlayerProvider() {
    _init();
  }

  Future<void> _init() async {
    _prefs = await SharedPreferences.getInstance();
    _loadFromPrefs();

    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());

    _player.createPositionStream(
      minPeriod: const Duration(milliseconds: 50),
      maxPeriod: const Duration(milliseconds: 50),
    ).listen((pos) {
      if (!_isDraggingSlider) {
        _position = pos;
        _updateLyricsIndex();
        notifyListeners();
      }
    });

    _player.durationStream.listen((dur) {
      _total = dur ?? Duration.zero;
      notifyListeners();
    });

    _player.playerStateStream.listen((state) {
      _isPlaying = state.playing;
      
      if (state.processingState == ProcessingState.completed) {
        if (_repeatMode == RepeatMode.one) {
          _player.seek(Duration.zero);
          _player.play();
        } else if (_repeatMode == RepeatMode.all) {
          skipNext();
        } else if (_currentIndex < _queue.length - 1) {
          skipNext();
        } else {
          _isPlaying = false;
        }
      }
      notifyListeners();
    });
  }

  void _loadFromPrefs() {
    // Load Liked Songs
    final liked = _prefs?.getStringList('liked_songs') ?? [];
    _likedSongIds.addAll(liked);

    // Load Recently Played
    final recentJson = _prefs?.getString('recently_played');
    if (recentJson != null) {
      // Need a way to map IDs back to Songs. For simplicity in this demo, 
      // we'd ideally have a global song registry.
      // For now, we'll assume the JSON contains full song data if needed, 
      // but usually just IDs is better.
    }

    // Load Notes
    final notesJson = _prefs?.getString('song_notes');
    if (notesJson != null) {
      final Map<String, dynamic> decoded = jsonDecode(notesJson);
      decoded.forEach((key, value) => _songNotes[key] = value.toString());
    }
    
    notifyListeners();
  }

  void _saveToPrefs() {
    _prefs?.setStringList('liked_songs', _likedSongIds.toList());
    _prefs?.setString('song_notes', jsonEncode(_songNotes));
  }

  void _updateLyricsIndex() {
    if (_currentLyrics.isNotEmpty) {
      final newIndex = LyricsRepository.getCurrentLineIndex(_currentLyrics, _position);
      if (newIndex != _currentLyricIndex) {
        _currentLyricIndex = newIndex;
        notifyListeners();
      }
    }
  }

  Future<void> playSong(Song song, {required List<Song> queue, required int index}) async {
    _originalQueue = List.from(queue);
    if (_isShuffling) {
      _queue = _buildShuffledQueue(_originalQueue, _originalQueue.indexOf(song));
      _currentIndex = 0;
    } else {
      _queue = List.from(queue);
      _currentIndex = index;
    }
    _addToRecentlyPlayed(song);
    await _loadAndPlay();
  }

  void _addToRecentlyPlayed(Song song) {
    _recentlyPlayed.removeWhere((s) => s.id == song.id);
    _recentlyPlayed.insert(0, song);
    if (_recentlyPlayed.length > 20) _recentlyPlayed.removeLast();
    
    // Save to prefs (simplified)
    notifyListeners();
  }

  Future<void> _loadAndPlay() async {
    if (_currentIndex < 0 || _currentIndex >= _queue.length) return;
    
    _isLoading = true;
    notifyListeners();

    try {
      await _player.setAsset(_queue[_currentIndex].audioPath);
      _player.play();
      _isPlaying = true;
      _position = Duration.zero;
      _loadLyrics();
      _generateDominantColor();
    } catch (e) {
      debugPrint('Error playing song: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _loadLyrics() {
    final song = currentSong;
    if (song == null) return;
    _currentLyrics = LyricsRepository.getLyrics(song.id) ?? [];
    _currentLyricIndex = 0;
    notifyListeners();
  }

  Future<void> _generateDominantColor() async {
    try {
      final song = currentSong;
      if (song == null) return;
      final gen = await PaletteGenerator.fromImageProvider(
        AssetImage(song.coverPath),
        size: const Size(200, 200),
      );
      _dominantColor = gen.dominantColor?.color ?? const Color(0xFF1DB954);
    } catch (e) {
      _dominantColor = const Color(0xFF1DB954);
    }
    notifyListeners();
  }

  void togglePlayPause() {
    if (_isPlaying) {
      _player.pause();
    } else {
      _player.play();
    }
  }

  Future<void> skipNext() async {
    if (_currentIndex < _queue.length - 1) {
      _currentIndex++;
      await _loadAndPlay();
    } else if (_repeatMode == RepeatMode.all) {
      _currentIndex = 0;
      await _loadAndPlay();
    }
  }

  Future<void> skipPrevious() async {
    if (_position.inSeconds > 3) {
      await _player.seek(Duration.zero);
    } else if (_currentIndex > 0) {
      _currentIndex--;
      await _loadAndPlay();
    } else {
      await _player.seek(Duration.zero);
    }
  }

  Future<void> seekTo(Duration position) async {
    await _player.seek(position);
    _position = position;
    _updateLyricsIndex();
    notifyListeners();
  }

  void beginSliderDrag() => _isDraggingSlider = true;
  
  void updatePositionPreview(Duration pos) {
    if (_isDraggingSlider) {
      _position = pos;
      _updateLyricsIndex();
      notifyListeners();
    }
  }

  void endSliderDrag(Duration position) {
    _isDraggingSlider = false;
    seekTo(position);
  }

  void toggleShuffle() {
    _isShuffling = !_isShuffling;
    final current = currentSong;
    if (current != null) {
      if (_isShuffling) {
        _queue = _buildShuffledQueue(_originalQueue, _originalQueue.indexOf(current));
        _currentIndex = 0;
      } else {
        _queue = List.from(_originalQueue);
        _currentIndex = _queue.indexOf(current);
      }
    }
    notifyListeners();
  }

  List<Song> _buildShuffledQueue(List<Song> original, int currentIdx) {
    final current = original[currentIdx];
    final rest = List<Song>.from(original)..removeAt(currentIdx)..shuffle();
    return [current, ...rest];
  }

  void cycleRepeat() {
    _repeatMode = RepeatMode.values[(_repeatMode.index + 1) % RepeatMode.values.length];
    notifyListeners();
  }

  void toggleLike(String songId) {
    if (_likedSongIds.contains(songId)) {
      _likedSongIds.remove(songId);
    } else {
      _likedSongIds.add(songId);
    }
    _saveToPrefs();
    notifyListeners();
  }

  bool isLiked(String songId) => _likedSongIds.contains(songId);

  Song? get currentSong => (_queue.isEmpty || _currentIndex < 0) ? null : _queue[_currentIndex];

  List<Song> get upcomingQueue {
    if (_queue.isEmpty || _currentIndex >= _queue.length - 1) return [];
    return _queue.sublist(_currentIndex + 1);
  }

  void addToQueue(Song song) {
    _queue.insert(_currentIndex + 1, song);
    notifyListeners();
  }

  // Playlist Management
  void createPlaylist(String name, String description) {
    final newPlaylist = Playlist(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      description: description,
    );
    _playlists.add(newPlaylist);
    notifyListeners();
  }

  void addSongToPlaylist(String playlistId, Song song) {
    final index = _playlists.indexWhere((p) => p.id == playlistId);
    if (index != -1) {
      final playlist = _playlists[index];
      if (!playlist.songs.any((s) => s.id == song.id)) {
        _playlists[index] = playlist.copyWith(
          songs: [...playlist.songs, song],
        );
        notifyListeners();
      }
    }
  }

  void deletePlaylist(String playlistId) {
    _playlists.removeWhere((p) => p.id == playlistId);
    notifyListeners();
  }

  // Sleep Timer
  void setSleepTimer(int minutes) {
    _sleepTimer?.cancel();
    if (minutes == 0) {
      _sleepTimerSecondsRemaining = 0;
      _sleepTimerStreamController.add(0);
      return;
    }
    
    _sleepTimerSecondsRemaining = minutes * 60;
    _sleepTimerStreamController.add(_sleepTimerSecondsRemaining);
    
    _sleepTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_sleepTimerSecondsRemaining > 0) {
        _sleepTimerSecondsRemaining--;
        _sleepTimerStreamController.add(_sleepTimerSecondsRemaining);
      } else {
        _player.pause();
        _sleepTimer?.cancel();
        _sleepTimerSecondsRemaining = 0;
        _sleepTimerStreamController.add(0);
        notifyListeners();
      }
    });
  }

  // Song Notes
  String? getNote(String songId) => _songNotes[songId];
  
  void setNote(String songId, String note) {
    _songNotes[songId] = note;
    _saveToPrefs();
    notifyListeners();
  }

  void toggleLyrics() {
    _showLyrics = !_showLyrics;
    notifyListeners();
  }

  @override
  void dispose() {
    _player.dispose();
    _sleepTimer?.cancel();
    _sleepTimerStreamController.close();
    super.dispose();
  }
}


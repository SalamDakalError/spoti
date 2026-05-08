// lib/screens/search_screen.dart
import 'package:flutter/material.dart';
import 'package:spoti/data/song_repository.dart';
import 'package:spoti/models/song.dart';
import 'package:spoti/widgets/song_tile.dart';
import 'package:spoti/theme/app_theme.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Song> _filteredSongs = [];
  bool _isSearching = false;

  final List<Map<String, dynamic>> _categories = [
    {'title': 'Pop', 'color': const Color(0xFF8400E7)},
    {'title': 'Hip-Hop', 'color': const Color(0xFFBA5D07)},
    {'title': 'Rock', 'color': const Color(0xFFE8115B)},
    {'title': 'R&B', 'color': const Color(0xFF148A08)},
    {'title': 'Electronic', 'color': const Color(0xFF0D73EC)},
    {'title': 'Jazz', 'color': const Color(0xFFE61E32)},
    {'title': 'Classical', 'color': const Color(0xFF1E3264)},
    {'title': 'K-Pop', 'color': const Color(0xFFE91429)},
  ];

  void _onSearchChanged(String query) {
    if (query.isEmpty) {
      setState(() {
        _isSearching = false;
        _filteredSongs = [];
      });
    } else {
      setState(() {
        _isSearching = true;
        _filteredSongs = SongRepository.allSongs.where((song) {
          return song.title.toLowerCase().contains(query.toLowerCase()) ||
                 song.artist.toLowerCase().contains(query.toLowerCase());
        }).toList();
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),
              const Text(
                'Search',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Container(
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(left: 12),
                      child: Icon(Icons.search, color: Colors.black, size: 20),
                    ),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: _onSearchChanged,
                        cursorColor: Colors.black,
                        style: const TextStyle(color: Colors.black, fontSize: 14),
                        decoration: const InputDecoration(
                          hintText: 'What do you want to listen to?',
                          hintStyle: TextStyle(color: Color(0xFF6A6A6A), fontSize: 14),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(horizontal: 8),
                        ),
                      ),
                    ),
                    if (_searchController.text.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.black, size: 20),
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                        },
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: _isSearching ? _buildSearchResults() : _buildBrowseAll(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    if (_filteredSongs.isEmpty) {
      return Center(
        child: Text(
          'No results found for "${_searchController.text}"',
          style: const TextStyle(color: AppTheme.spotifyGray, fontSize: 14),
        ),
      );
    }
    return ListView.builder(
      itemCount: _filteredSongs.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'Showing ${_filteredSongs.length} results for "${_searchController.text}"',
              style: const TextStyle(color: AppTheme.spotifyGray, fontSize: 12),
            ),
          );
        }
        final song = _filteredSongs[index - 1];
        return SongTile(
          song: song,
          index: SongRepository.allSongs.indexOf(song),
          allSongs: SongRepository.allSongs,
        );
      },
    );
  }

  Widget _buildBrowseAll() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Browse all',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.6,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
            ),
            itemCount: _categories.length,
            itemBuilder: (context, index) {
              final cat = _categories[index];
              return Container(
                decoration: BoxDecoration(
                  color: cat['color'],
                  borderRadius: BorderRadius.circular(4),
                ),
                padding: const EdgeInsets.all(12),
                alignment: Alignment.bottomLeft,
                child: Text(
                  cat['title'],
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

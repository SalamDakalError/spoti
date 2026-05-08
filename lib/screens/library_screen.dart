// lib/screens/library_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:spoti/providers/player_provider.dart';
import 'package:spoti/models/playlist.dart';
import 'package:spoti/data/song_repository.dart';
import 'package:spoti/widgets/song_tile.dart';
import 'package:spoti/theme/app_theme.dart';
import 'package:spoti/models/song.dart' as spoti_song;
import 'package:spoti/screens/playlist_detail_screen.dart';
import 'package:spoti/widgets/shimmer_loading.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  bool _isGridView = false;
  String _selectedFilter = 'Playlists';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _simulateLoading();
  }

  Future<void> _simulateLoading() async {
    await Future.delayed(const Duration(milliseconds: 1500));
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  void _onFilterChanged(String filter) {
    setState(() => _selectedFilter = filter);
  }

  void _showCreatePlaylistDialog() {
    final nameController = TextEditingController();
    final descController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.spotifyElevated,
        title: const Text('New Playlist'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Playlist Name'),
              autofocus: true,
            ),
            TextField(
              controller: descController,
              decoration: const InputDecoration(labelText: 'Description (optional)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL', style: TextStyle(color: AppTheme.spotifyGray)),
          ),
          TextButton(
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                context.read<PlayerProvider>().createPlaylist(
                  nameController.text,
                  descController.text,
                );
                Navigator.pop(context);
              }
            },
            child: const Text('CREATE', style: TextStyle(color: AppTheme.spotifyGreen)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final playerProvider = context.watch<PlayerProvider>();
    final playlists = playerProvider.playlists;
    
    List<dynamic> items = [];
    if (_selectedFilter == 'Playlists') {
      items = playlists;
    } else if (_selectedFilter == 'Artists') {
       items = SongRepository.allSongs.map((s) => s.artist).toSet().toList();
    } else if (_selectedFilter == 'Albums') {
       items = SongRepository.allSongs.map((s) => s.album).toSet().toList();
    } else if (_selectedFilter == 'Downloaded') {
       items = SongRepository.allSongs.take(3).toList();
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 18,
                    backgroundColor: AppTheme.spotifyDimGray,
                    child: Text('U', style: TextStyle(color: Colors.white, fontSize: 14)),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Your Library',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.search, color: AppTheme.spotifyGray),
                    onPressed: () {},
                  ),
                  IconButton(
                    icon: const Icon(Icons.add, color: AppTheme.spotifyGray),
                    onPressed: _showCreatePlaylistDialog,
                  ),
                ],
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  _buildFilterChip('Playlists', isSelected: _selectedFilter == 'Playlists', onTap: () => _onFilterChanged('Playlists')),
                  const SizedBox(width: 8),
                  _buildFilterChip('Artists', isSelected: _selectedFilter == 'Artists', onTap: () => _onFilterChanged('Artists')),
                  const SizedBox(width: 8),
                  _buildFilterChip('Albums', isSelected: _selectedFilter == 'Albums', onTap: () => _onFilterChanged('Albums')),
                  const SizedBox(width: 8),
                  _buildFilterChip('Downloaded', isSelected: _selectedFilter == 'Downloaded', onTap: () => _onFilterChanged('Downloaded')),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const Icon(Icons.swap_vert, size: 16, color: AppTheme.spotifyGray),
                  const SizedBox(width: 4),
                  const Text('Recents', style: TextStyle(fontSize: 12, color: AppTheme.spotifyGray)),
                  const Spacer(),
                  IconButton(
                    icon: Icon(
                      _isGridView ? Icons.list_rounded : Icons.grid_view_rounded,
                      size: 20,
                      color: AppTheme.spotifyGray,
                    ),
                    onPressed: () => setState(() => _isGridView = !_isGridView),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _isLoading 
                ? _buildShimmerLoading()
                : (_isGridView ? _buildGridView(items) : _buildListView(items)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, {bool isSelected = false, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.spotifyGreen : AppTheme.spotifyElevated,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return ListView.builder(
      itemCount: 8,
      itemBuilder: (context, index) => ShimmerLoading(child: ShimmerLoading.songTile()),
    );
  }

  Widget _buildListView(List<dynamic> items) {
    if (items.isEmpty && _selectedFilter == 'Playlists') {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.playlist_add, size: 64, color: AppTheme.spotifyGray),
            const SizedBox(height: 16),
            const Text('Create your first playlist'),
            ElevatedButton(
              onPressed: _showCreatePlaylistDialog,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.white),
              child: const Text('CREATE PLAYLIST', style: TextStyle(color: Colors.black)),
            )
          ],
        ),
      );
    }
    return ListView.builder(
      itemCount: items.length + (_selectedFilter == 'Playlists' ? 1 : 0),
      itemBuilder: (context, index) {
        if (_selectedFilter == 'Playlists' && index == 0) {
           return ListTile(
            leading: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF450AF5), Color(0xFFC4EFD9)],
                ),
              ),
              child: const Icon(Icons.favorite, color: Colors.white),
            ),
            title: const Text('Liked Songs', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            subtitle: const Text('Playlist • 124 songs', style: TextStyle(fontSize: 12, color: AppTheme.spotifyGray)),
            onTap: () {},
          );
        }

        final item = items[_selectedFilter == 'Playlists' ? index - 1 : index];

        if (item is Playlist) {
           return Dismissible(
             key: Key(item.id),
             direction: DismissDirection.endToStart,
             background: Container(
               color: Colors.red,
               alignment: Alignment.centerRight,
               padding: const EdgeInsets.only(right: 20),
               child: const Icon(Icons.delete, color: Colors.white),
             ),
             onDismissed: (_) {
               context.read<PlayerProvider>().deletePlaylist(item.id);
             },
             child: ListTile(
               leading: Container(
                 width: 56,
                 height: 56,
                 decoration: BoxDecoration(
                   borderRadius: BorderRadius.circular(4),
                   color: AppTheme.spotifyElevated,
                 ),
                 child: item.coverPath != null
                   ? ClipRRect(
                       borderRadius: BorderRadius.circular(4),
                       child: Image.asset(item.coverPath!, fit: BoxFit.cover),
                     )
                   : const Icon(Icons.music_note, color: AppTheme.spotifyGray),
               ),
               title: Text(item.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
               subtitle: Text('Playlist • ${item.songs.length} songs', style: const TextStyle(fontSize: 12, color: AppTheme.spotifyGray)),
               onTap: () {
                 Navigator.push(
                   context,
                   MaterialPageRoute(builder: (context) => PlaylistDetailScreen(playlist: item)),
                 );
               },
               onLongPress: () {
                 _showPlaylistOptions(item);
               },
             ),
           );
        } else if (item is spoti_song.Song) {
           return SongTile(song: item, index: index, allSongs: items.cast<spoti_song.Song>());
        } else {
           return ListTile(
             leading: const CircleAvatar(backgroundColor: AppTheme.spotifyElevated, child: Icon(Icons.person, color: AppTheme.spotifyGray)),
             title: Text(item.toString()),
             subtitle: Text(_selectedFilter == 'Artists' ? 'Artist' : 'Album'),
           );
        }
      },
    );
  }

  void _showPlaylistOptions(Playlist playlist) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.spotifySurface,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.play_arrow),
            title: const Text('Play'),
            onTap: () {
               if (playlist.songs.isNotEmpty) {
                 context.read<PlayerProvider>().playSong(playlist.songs.first, queue: playlist.songs, index: 0);
               }
               Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.add_to_photos_outlined),
            title: const Text('Add to queue'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: const Text('Edit'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline, color: Colors.red),
            title: const Text('Delete', style: TextStyle(color: Colors.red)),
            onTap: () {
              context.read<PlayerProvider>().deletePlaylist(playlist.id);
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildGridView(List<dynamic> items) {
     return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
      ),
      itemCount: items.length + (_selectedFilter == 'Playlists' ? 1 : 0),
      itemBuilder: (context, index) {
        if (_selectedFilter == 'Playlists' && index == 0) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF450AF5), Color(0xFFC4EFD9)],
                    ),
                  ),
                  child: const Center(child: Icon(Icons.favorite, color: Colors.white, size: 48)),
                ),
              ),
              const SizedBox(height: 8),
              const Text('Liked Songs', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600), maxLines: 1),
              const Text('Playlist • 124 songs', style: TextStyle(fontSize: 12, color: AppTheme.spotifyGray)),
            ],
          );
        }

        final item = items[_selectedFilter == 'Playlists' ? index - 1 : index];

        if (item is Playlist) {
          return GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => PlaylistDetailScreen(playlist: item))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: AppTheme.spotifyElevated,
                    ),
                    child: item.coverPath != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(item.coverPath!, fit: BoxFit.cover),
                        )
                      : const Center(child: Icon(Icons.music_note, color: AppTheme.spotifyGray, size: 48)),
                  ),
                ),
                const SizedBox(height: 8),
                Text(item.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600), maxLines: 1),
                Text('Playlist • ${item.songs.length} songs', style: const TextStyle(fontSize: 12, color: AppTheme.spotifyGray)),
              ],
            ),
          );
        } else if (item is spoti_song.Song) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(item.coverPath, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(height: 8),
              Text(item.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600), maxLines: 1),
              Text('Artist • ${item.artist}', style: const TextStyle(fontSize: 12, color: AppTheme.spotifyGray)),
            ],
          );
        } else {
           return Column(
             children: [
               const Expanded(child: CircleAvatar(radius: 60, backgroundColor: AppTheme.spotifyElevated, child: Icon(Icons.person, size: 48))),
               const SizedBox(height: 8),
               Text(item.toString()),
             ],
           );
        }
      },
    );
  }
}

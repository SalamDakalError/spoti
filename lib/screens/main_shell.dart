// lib/screens/main_shell.dart
import 'package:flutter/material.dart';
import 'package:spoti/screens/home_screen.dart';
import 'package:spoti/screens/search_screen.dart';
import 'package:spoti/screens/library_screen.dart';
import 'package:spoti/widgets/mini_player.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    SearchScreen(),
    LibraryScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth <= 480;
        final isDesktop = constraints.maxWidth > 768;

        return Scaffold(
          body: Row(
            children: [
              if (!isMobile)
                NavigationRail(
                  backgroundColor: AppTheme.spotifyBlack,
                  extended: isDesktop,
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (index) => setState(() => _selectedIndex = index),
                  labelType: isDesktop ? NavigationRailLabelType.none : NavigationRailLabelType.all,
                  selectedIconTheme: const IconThemeData(color: Colors.white),
                  unselectedIconTheme: const IconThemeData(color: AppTheme.spotifyGray),
                  selectedLabelTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  unselectedLabelTextStyle: const TextStyle(color: AppTheme.spotifyGray),
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home_filled),
                      label: Text('Home'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.search),
                      label: Text('Search'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.library_music_outlined),
                      selectedIcon: Icon(Icons.library_music),
                      label: Text('Your Library'),
                    ),
                  ],
                ),
              Expanded(
                child: Column(
                  children: [
                    Expanded(
                      child: IndexedStack(
                        index: _selectedIndex,
                        children: _screens,
                      ),
                    ),
                    const MiniPlayer(),
                  ],
                ),
              ),
              if (isDesktop)
                Container(
                  width: 280,
                  decoration: const BoxDecoration(
                    border: Border(left: BorderSide(color: Colors.white12)),
                  ),
                  child: const Center(child: Text('Extra Panel (Queue/Info)', style: TextStyle(color: AppTheme.spotifyGray))),
                ),
            ],
          ),
          bottomNavigationBar: isMobile 
            ? Theme(
                data: ThemeData(
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                ),
                child: BottomNavigationBar(
                  currentIndex: _selectedIndex,
                  onTap: (index) => setState(() => _selectedIndex = index),
                  backgroundColor: AppTheme.spotifyBlack.withOpacity(0.95),
                  selectedItemColor: Colors.white,
                  unselectedItemColor: AppTheme.spotifyGray,
                  items: const [
                    BottomNavigationBarItem(
                      icon: Icon(Icons.home_outlined),
                      activeIcon: Icon(Icons.home_filled),
                      label: 'Home',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.search),
                      activeIcon: Icon(Icons.search),
                      label: 'Search',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.library_music_outlined),
                      activeIcon: Icon(Icons.library_music),
                      label: 'Your Library',
                    ),
                  ],
                ),
              )
            : null,
        );
      },
    );
  }
}

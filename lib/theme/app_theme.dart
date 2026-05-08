// lib/theme/app_theme.dart
import 'package:flutter/material.dart';

class AppTheme {
  static const spotifyGreen = Color(0xFF1DB954);
  static const spotifyBlack = Color(0xFF000000);
  static const spotifyDarkBase = Color(0xFF121212);
  static const spotifySurface = Color(0xFF1E1E1E);
  static const spotifyElevated = Color(0xFF282828);
  static const spotifyHighlight = Color(0xFF333333);
  static const spotifyWhite = Color(0xFFFFFFFF);
  static const spotifyGray = Color(0xFFB3B3B3);
  static const spotifyDimGray = Color(0xFF535353);

  static final darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: spotifyDarkBase,
    useMaterial3: false,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      iconTheme: IconThemeData(color: spotifyWhite),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: spotifyBlack,
      selectedItemColor: spotifyWhite,
      unselectedItemColor: spotifyGray,
      selectedLabelStyle: TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
      unselectedLabelStyle: TextStyle(fontSize: 10, fontWeight: FontWeight.w400),
      showSelectedLabels: true,
      showUnselectedLabels: true,
      type: BottomNavigationBarType.fixed,
    ),
    sliderTheme: const SliderThemeData(
      activeTrackColor: spotifyWhite,
      inactiveTrackColor: spotifyDimGray,
      thumbColor: spotifyWhite,
      overlayColor: Colors.transparent,
      trackHeight: 3.0,
      thumbShape: RoundSliderThumbShape(enabledThumbRadius: 6),
    ),
    iconTheme: const IconThemeData(
      color: spotifyWhite,
      size: 24,
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: spotifyWhite),
      bodyMedium: TextStyle(color: spotifyWhite),
    ),
  );
}

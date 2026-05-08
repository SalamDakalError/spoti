// lib/app.dart
import 'package:flutter/material.dart';
import 'package:spoti/screens/main_shell.dart';
import 'package:spoti/theme/app_theme.dart';

class SpotifyCloneApp extends StatelessWidget {
  const SpotifyCloneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Spoti',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const MainShell(),
    );
  }
}

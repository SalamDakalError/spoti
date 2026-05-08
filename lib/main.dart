// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:spoti/app.dart';
import 'package:spoti/providers/player_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => PlayerProvider(),
      child: const SpotifyCloneApp(),
    ),
  );
}

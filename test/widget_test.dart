// test/widget_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:spoti/app.dart';
import 'package:spoti/providers/player_provider.dart';

void main() {
  testWidgets('App smoke test - Home screen loads and displays sections', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    // We wrap SpotifyCloneApp with PlayerProvider as in main.dart
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => PlayerProvider(),
        child: const SpotifyCloneApp(),
      ),
    );

    // Allow initial builds to complete
    await tester.pump();

    // 1. Verify that the greeting is present (Good morning/afternoon/evening)
    final greetingFinder = find.byWidgetPredicate(
      (widget) => widget is Text && (widget.data?.contains('Good ') ?? false),
    );
    expect(greetingFinder, findsOneWidget);

    // 2. Verify that the navigation bar is present and has the correct items
    expect(find.byType(BottomNavigationBar), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
    expect(find.text('Your Library'), findsOneWidget);

    // 3. Verify that the main content sections are visible
    expect(find.text('Made for you'), findsOneWidget);
    expect(find.text('Recently played'), findsOneWidget);
  });

  testWidgets('Navigation smoke test - Switching tabs works', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => PlayerProvider(),
        child: const SpotifyCloneApp(),
      ),
    );

    // Tap on Search tab
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();

    // Verify Search screen elements
    expect(find.text('Search'), findsAtLeastNWidgets(1));

    // Tap on Library tab
    await tester.tap(find.text('Your Library'));
    await tester.pumpAndSettle();

    // Verify Library screen
    expect(find.text('Your Library'), findsAtLeastNWidgets(1));
  });
}

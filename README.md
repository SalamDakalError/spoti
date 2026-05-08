# Spoti - Advanced Flutter Music Player

A high-performance Spotify clone built with Flutter, focusing on real-time lyric synchronization and dynamic UI/UX.

## Key Technical Features

### 1. High-Precision Lyric Sync
- **Precision Timing**: Utilizes a 50ms `positionStream` interval (configured via `minPeriod` and `maxPeriod`) in `PlayerProvider` to ensure lyrics track perfectly with the audio.
- **Optimized UI Updates**: Employs `Selector` and `Consumer` patterns to prevent full-screen rebuilds. Only the active lyric line and progress indicators update at high frequencies.
- **Scroll Synchronization**: Implements an automated scrolling logic in `LyricsView` that calculates the viewport center to keep the active line prominent without "fighting" user interactions.

### 2. Dynamic Theming
- **Adaptive Backgrounds**: Integrated `palette_generator` to extract dominant colors from album art, creating a fluid, immersive background gradient in the Now Playing screen.

### 3. State Management
- Built using the **Provider** pattern for a clean, modular architecture.
- Logic is separated into `PlayerProvider` (engine), `SongRepository` (data), and specialized widgets.

## Getting Started

### Prerequisites
- Flutter SDK (>=3.0.0)
- Android Studio / VS Code

### Installation
1. Clone the repository.
2. Run `flutter pub get`.
3. Run `flutter run`.

## Testing
The project includes smoke tests in `test/widget_test.dart` that verify:
- App initialization and Home screen rendering.
- Tab navigation between Home, Search, and Library.
- UI consistency across state changes.

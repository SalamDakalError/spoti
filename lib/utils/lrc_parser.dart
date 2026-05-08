// lib/utils/lrc_parser.dart
import 'package:spoti/models/lyric_line.dart';

class LrcParser {
  static List<LyricLine> parse(String lrcContent) {
    final lines = lrcContent.split('\n');
    final result = <LyricLine>[];
    final regex = RegExp(r'\[(\d+):(\d+)\.(\d+)\](.*)');
    
    for (final line in lines) {
      final match = regex.firstMatch(line.trim());
      if (match != null) {
        final minutes = int.parse(match.group(1)!);
        final seconds = int.parse(match.group(2)!);
        final centiseconds = int.parse(match.group(3)!);
        final text = match.group(4)!.trim();
        
        result.add(LyricLine(
          timestamp: Duration(
            minutes: minutes,
            seconds: seconds,
            milliseconds: centiseconds * 10,
          ),
          text: text,
        ));
      }
    }
    
    result.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    return result;
  }
}

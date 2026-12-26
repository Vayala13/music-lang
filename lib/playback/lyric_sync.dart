import '../models/song.dart';

/// The line and word being sung. Both are -1 before the first line starts.
typedef LyricCursor = ({int line, int word});

LyricCursor cursorAt(List<LyricLine> lines, int positionMs) {
  final line = lines.lastIndexWhere((line) => line.startMs <= positionMs);
  if (line < 0) return (line: -1, word: -1);
  return (line: line, word: _wordAt(lines[line], positionMs));
}

/// Word times are estimated: each word gets a share of the line that matches
/// its number of syllables.
int _wordAt(LyricLine line, int positionMs) {
  final syllables = [
    for (final word in line.words) word.pronunciation.split('-').length,
  ];
  final total = syllables.fold(0, (sum, count) => sum + count);
  final progress =
      (positionMs - line.startMs) / (line.endMs - line.startMs) * total;
  var end = 0;
  for (final (index, count) in syllables.indexed) {
    end += count;
    if (progress < end) return index;
  }
  return line.words.length - 1;
}

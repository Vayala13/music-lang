enum Language {
  russian('Russian', 'Русский'),
  spanish('Spanish', 'Español'),
  korean('Korean', '한국어'),
  japanese('Japanese', '日本語'),
  french('French', 'Français'),
  italian('Italian', 'Italiano');

  const Language(this.label, this.nativeName);

  final String label;
  final String nativeName;
}

enum Genre {
  pop('Pop'),
  rap('Rap / Hip-Hop'),
  rock('Rock'),
  folk('Folk / Traditional'),
  ballad('Ballad');

  const Genre(this.label);

  final String label;
}

enum Difficulty {
  easy('Easy'),
  medium('Medium'),
  hard('Hard');

  const Difficulty(this.label);

  final String label;
}

class Song {
  const Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.language,
    required this.genre,
    required this.difficulty,
    required this.audioPath,
    required this.coverPath,
    required this.lines,
    this.listenOnly = false,
    this.explicit = false,
    this.titleTranslation,
    this.titleWords = const [],
    this.lesson = const [],
  });

  factory Song.fromJson(Map<String, dynamic> json) => Song(
    id: json['id'] as String,
    title: json['title'] as String,
    artist: json['artist'] as String,
    language: Language.values.byName(json['language'] as String),
    genre: Genre.values.byName(json['genre'] as String),
    difficulty: switch (json['difficulty'] as String?) {
      null => null,
      final name => Difficulty.values.byName(name),
    },
    audioPath: json['audioPath'] as String?,
    coverPath: json['coverPath'] as String?,
    lines: [
      for (final line in json['lines'] as List<dynamic>)
        LyricLine.fromJson(line as Map<String, dynamic>),
    ],
    listenOnly: json['listenOnly'] as bool? ?? false,
    explicit: json['explicit'] as bool? ?? false,
    titleTranslation: json['titleTranslation'] as String?,
    lesson: [
      for (final line in json['lesson'] as List<dynamic>? ?? const [])
        LyricLine.fromJson(line as Map<String, dynamic>),
    ],
    titleWords: [
      for (final word in json['titleWords'] as List<dynamic>? ?? const [])
        LyricWord.fromJson(word as Map<String, dynamic>),
    ],
  );

  final String id;
  final String title;
  final String artist;
  final Language language;
  final Genre genre;

  /// Null for listen-only songs.
  final Difficulty? difficulty;

  /// Null until the song has a real recording.
  final String? audioPath;

  /// Null until the song has cover art.
  final String? coverPath;
  final List<LyricLine> lines;

  /// True when we have no rights to show the lyrics, so [lines] is empty.
  final bool listenOnly;
  final bool explicit;
  final String? titleTranslation;

  /// Words of the title, positioned within [title].
  final List<LyricWord> titleWords;

  /// Original practice sentences on the song's theme. These are not lyrics.
  final List<LyricLine> lesson;
}

class LyricLine {
  const LyricLine({
    required this.startMs,
    required this.endMs,
    required this.original,
    required this.pronunciation,
    required this.translation,
    required this.words,
  });

  factory LyricLine.fromJson(Map<String, dynamic> json) => LyricLine(
    startMs: json['startMs'] as int,
    endMs: json['endMs'] as int,
    original: json['original'] as String,
    pronunciation: json['pronunciation'] as String,
    translation: json['translation'] as String,
    words: [
      for (final word in json['words'] as List<dynamic>)
        LyricWord.fromJson(word as Map<String, dynamic>),
    ],
  );

  final int startMs;
  final int endMs;
  final String original;
  final String pronunciation;
  final String translation;
  final List<LyricWord> words;
}

class LyricWord {
  const LyricWord({
    required this.original,
    required this.pronunciation,
    required this.meaning,
    required this.charStart,
    required this.charEnd,
  });

  factory LyricWord.fromJson(Map<String, dynamic> json) => LyricWord(
    original: json['original'] as String,
    pronunciation: json['pronunciation'] as String,
    meaning: json['meaning'] as String,
    charStart: json['charStart'] as int,
    charEnd: json['charEnd'] as int,
  );

  final String original;
  final String pronunciation;
  final String meaning;

  /// Position in the line's original text. [charEnd] is exclusive.
  final int charStart;
  final int charEnd;
}

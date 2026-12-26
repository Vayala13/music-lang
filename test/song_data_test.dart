import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:music_lang/data/song_repository.dart';
import 'package:music_lang/models/song.dart';

List<String> findProblems(Song song) {
  final problems = findLineProblems(song, song.lesson);
  if (song.listenOnly) {
    if (song.lines.isNotEmpty) problems.add('${song.id}: has lyrics');
    if (song.titleTranslation == null || song.titleWords.isEmpty) {
      problems.add('${song.id}: no title lesson');
    }
    for (final word in song.titleWords) {
      if (song.title.substring(word.charStart, word.charEnd) != word.original) {
        problems.add('${song.id}: title position for ${word.original}');
      }
    }
    if (song.lesson.isEmpty) problems.add('${song.id}: no lesson');
    return problems;
  }
  if (song.lines.isEmpty) problems.add('${song.id}: no lines');
  if (song.difficulty == null) problems.add('${song.id}: no difficulty');
  return problems..addAll(findLineProblems(song, song.lines));
}

List<String> findLineProblems(Song song, List<LyricLine> lines) {
  final problems = <String>[];
  var previousEnd = 0;
  for (final (i, line) in lines.indexed) {
    void report(String text) => problems.add('${song.id} line ${i + 1}: $text');

    if (line.startMs < previousEnd) report('overlaps the line before');
    if (line.endMs <= line.startMs) report('ends before it starts');
    previousEnd = line.endMs;
    if ([
      line.original,
      line.pronunciation,
      line.translation,
    ].any((text) => text.trim().isEmpty)) {
      report('empty text');
    }

    if (line.pronunciation !=
        line.words.map((word) => word.pronunciation).join(' ')) {
      report('pronunciation does not match its words');
    }

    var previousChar = 0;
    final uncovered = StringBuffer();
    for (final word in line.words) {
      if (word.charStart < previousChar ||
          word.charEnd <= word.charStart ||
          word.charEnd > line.original.length) {
        report('bad position for ${word.original}');
        return problems;
      }
      if (line.original.substring(word.charStart, word.charEnd) !=
          word.original) {
        report('position does not match ${word.original}');
      }
      if (word.pronunciation.trim().isEmpty || word.meaning.trim().isEmpty) {
        report('missing details for ${word.original}');
      }
      uncovered.write(line.original.substring(previousChar, word.charStart));
      previousChar = word.charEnd;
    }
    uncovered.write(line.original.substring(previousChar));
    if (RegExp(r'\p{L}', unicode: true).hasMatch(uncovered.toString())) {
      report('has a word that cannot be tapped');
    }
  }
  return problems;
}

void main() {
  final source = File(songsAssetPath).readAsStringSync();

  Song brokenSong(void Function(Map<String, dynamic> line) breakLine) {
    final json = (jsonDecode(source) as List).first as Map<String, dynamic>;
    breakLine((json['lines'] as List)[1] as Map<String, dynamic>);
    return Song.fromJson(json);
  }

  test('all songs are valid', () {
    final songs = parseSongs(source);
    expect(songs.expand(findProblems), isEmpty);
    expect(songs.map((song) => song.id).toSet(), hasLength(songs.length));
  });

  test('Russian has a folk song and a ballad', () {
    final russian = parseSongs(source)
        .where((song) => song.language == Language.russian);
    expect(
      russian.map((song) => song.genre),
      containsAll([Genre.folk, Genre.ballad]),
    );
  });

  test('bad timestamps are caught', () {
    expect(findProblems(brokenSong((l) => l['startMs'] = 0)), isNotEmpty);
    expect(findProblems(brokenSong((l) => l['endMs'] = 1)), isNotEmpty);
  });

  test('bad word positions are caught', () {
    expect(
      findProblems(brokenSong((l) => (l['words'] as List)[0]['charEnd'] = 1)),
      isNotEmpty,
    );
    expect(
      findProblems(brokenSong((l) => (l['words'] as List).removeLast())),
      isNotEmpty,
    );
  });

  test('missing fields are caught', () {
    expect(
      () => brokenSong((l) => l.remove('translation')),
      throwsA(isA<TypeError>()),
    );
  });
}
